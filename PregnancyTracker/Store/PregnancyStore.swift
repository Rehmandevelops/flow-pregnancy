// PregnancyStore.swift — on-device JSON store.
//
// No account, no network, nothing leaves the phone. Data lives in
// Application Support/PregnancyTracker/data.json, written atomically so
// a crash mid-save can never leave a half-written file. A fresh install
// starts empty (onboarding) — there is no sample/demo data.
//
// If the file exists but cannot be decoded, it is renamed aside as
// data-corrupt-<timestamp>.json rather than overwritten, so the user's
// original bytes survive for possible recovery, and `lastError` tells
// the UI what happened.

import Foundation
import Observation

@Observable
final class PregnancyStore {
    private(set) var data: AppData
    private(set) var lastError: String?

    private let directory: URL
    private let fileURL: URL
    private let calendar: Calendar

    /// - Parameter directory: injectable for tests; nil uses
    ///   Application Support/PregnancyTracker.
    init(directory: URL? = nil) {
        self.calendar = .current
        let base = directory ?? Self.defaultDirectory()
        self.directory = base
        self.fileURL = base.appendingPathComponent("data.json")

        let result = Self.load(from: fileURL, in: base)
        self.data = result.data
        self.lastError = result.error
    }

    #if DEBUG
    /// Screenshot runs only (see ScreenRouting.swift): starts from
    /// seeded sample data in a throwaway folder, never user data.
    init(directory: URL, seededData: AppData) {
        self.calendar = .current
        self.directory = directory
        self.fileURL = directory.appendingPathComponent("data.json")
        self.data = seededData
        self.lastError = nil
    }
    #endif

    private static func defaultDirectory() -> URL {
        let support = FileManager.default.urls(for: .applicationSupportDirectory,
                                               in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return support.appendingPathComponent("PregnancyTracker", isDirectory: true)
    }

    private static func load(from fileURL: URL, in directory: URL)
        -> (data: AppData, error: String?) {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            // First launch: start empty, write nothing until first mutation.
            return (.empty, nil)
        }
        do {
            let raw = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return (try decoder.decode(AppData.self, from: raw), nil)
        } catch {
            // Preserve the unreadable file instead of destroying it.
            let stamp = Int(Date().timeIntervalSince1970)
            let aside = directory.appendingPathComponent("data-corrupt-\(stamp).json")
            try? FileManager.default.moveItem(at: fileURL, to: aside)
            return (.empty,
                    "Your saved data could not be read, so the app started fresh. "
                    + "The original file was kept on this device as \(aside.lastPathComponent).")
        }
    }

    /// Persists current data atomically. Called by every mutation.
    func save() {
        do {
            try FileManager.default.createDirectory(at: directory,
                                                    withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let raw = try encoder.encode(data)
            try raw.write(to: fileURL, options: [.atomic])
            lastError = nil
        } catch {
            lastError = "Could not save on this device. Your last change may not be kept."
        }
    }

    // MARK: - Convenience

    var profile: Profile? { data.profile }
    var isOnboarded: Bool { data.hasCompletedOnboarding && data.profile != nil }
    var todayLog: DailyLog? { log(for: Date()) }

    var upcomingAppointments: [Appointment] {
        let startOfToday = calendar.startOfDay(for: Date())
        return data.appointments
            .filter { $0.date >= startOfToday }
            .sorted { $0.date < $1.date }
    }

    var nextAppointment: Appointment? { upcomingAppointments.first }

    /// Recorded weights, oldest first, for charting.
    var weightLogs: [(date: Date, kg: Double)] {
        data.logs
            .compactMap { log in log.weightKg.map { (date: log.date, kg: $0) } }
            .sorted { $0.date < $1.date }
    }

    // MARK: - Onboarding & profile

    /// Finishes onboarding: stores the profile, seeds the editable
    /// checklist starter templates if none exist yet, and schedules the
    /// daily reminder if the user turned it on.
    func completeOnboarding(profile: Profile) {
        data.profile = profile
        data.hasCompletedOnboarding = true
        if data.checklistItems.isEmpty {
            data.checklistItems = AppData.defaultChecklistItems()
        }
        save()
        applyReminderSettings(from: profile)
    }

    func updateProfile(_ profile: Profile) {
        data.profile = profile
        save()
        applyReminderSettings(from: profile)
    }

    private func applyReminderSettings(from profile: Profile) {
        if profile.reminderEnabled {
            let hour = profile.reminderHour
            let minute = profile.reminderMinute
            Task { await NotificationService.scheduleDailyReminder(hour: hour, minute: minute) }
        } else {
            NotificationService.cancelDailyReminder()
        }
    }

    // MARK: - Daily logs

    func log(for date: Date) -> DailyLog? {
        data.logs.first { calendar.isDate($0.date, inSameDayAs: date) }
    }

    /// Inserts or replaces the log for its calendar day — one per day.
    /// The stored date is normalised to start-of-day, and an existing
    /// entry keeps its id so UI identity stays stable across edits.
    func upsertLog(_ log: DailyLog) {
        var entry = log
        entry.date = calendar.startOfDay(for: log.date)
        if let index = data.logs.firstIndex(where: {
            calendar.isDate($0.date, inSameDayAs: entry.date)
        }) {
            entry.id = data.logs[index].id
            data.logs[index] = entry
        } else {
            data.logs.append(entry)
        }
        data.logs.sort { $0.date > $1.date }
        save()
    }

    func deleteLog(id: UUID) {
        data.logs.removeAll { $0.id == id }
        save()
    }

    // MARK: - Kick & contraction sessions

    func addKickSession(_ session: KickSession) {
        data.kickSessions.removeAll { $0.id == session.id }
        data.kickSessions.append(session)
        data.kickSessions.sort { $0.startedAt > $1.startedAt }
        save()
    }

    func deleteKickSession(id: UUID) {
        data.kickSessions.removeAll { $0.id == id }
        save()
    }

    func addContractionSession(_ session: ContractionSession) {
        data.contractionSessions.removeAll { $0.id == session.id }
        data.contractionSessions.append(session)
        data.contractionSessions.sort { $0.startedAt > $1.startedAt }
        save()
    }

    func deleteContractionSession(id: UUID) {
        data.contractionSessions.removeAll { $0.id == id }
        save()
    }

    // MARK: - Appointments

    func addAppointment(_ appointment: Appointment) {
        data.appointments.removeAll { $0.id == appointment.id }
        data.appointments.append(appointment)
        data.appointments.sort { $0.date < $1.date }
        save()
        Task { await NotificationService.scheduleAppointmentReminder(appointment) }
    }

    func updateAppointment(_ appointment: Appointment) {
        if let index = data.appointments.firstIndex(where: { $0.id == appointment.id }) {
            data.appointments[index] = appointment
        } else {
            data.appointments.append(appointment)
        }
        data.appointments.sort { $0.date < $1.date }
        save()
        // Scheduling replaces any previous reminder for this id, and
        // honours reminderEnabled == false by cancelling.
        Task { await NotificationService.scheduleAppointmentReminder(appointment) }
    }

    func deleteAppointment(id: UUID) {
        data.appointments.removeAll { $0.id == id }
        save()
        NotificationService.cancelAppointmentReminder(id: id)
    }

    // MARK: - Checklists

    func toggleChecklistItem(id: UUID) {
        guard let index = data.checklistItems.firstIndex(where: { $0.id == id }) else { return }
        data.checklistItems[index].isDone.toggle()
        save()
    }

    func addChecklistItem(kind: ChecklistKind, title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let nextOrder = (data.checklistItems
            .filter { $0.kind == kind }
            .map(\.sortOrder)
            .max() ?? -1) + 1
        data.checklistItems.append(
            ChecklistItem(kind: kind, title: trimmed, isDone: false, sortOrder: nextOrder))
        save()
    }

    func deleteChecklistItem(id: UUID) {
        data.checklistItems.removeAll { $0.id == id }
        save()
    }

    // MARK: - Baby names

    func addBabyName(name: String, note: String = "") {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        data.babyNames.append(BabyName(name: trimmed, note: note, isFavorite: false))
        save()
    }

    func toggleFavoriteName(id: UUID) {
        guard let index = data.babyNames.firstIndex(where: { $0.id == id }) else { return }
        data.babyNames[index].isFavorite.toggle()
        save()
    }

    func deleteBabyName(id: UUID) {
        data.babyNames.removeAll { $0.id == id }
        save()
    }

    // MARK: - Doctor questions

    func addDoctorQuestion(text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        data.doctorQuestions.append(DoctorQuestion(text: trimmed))
        save()
    }

    func toggleDoctorQuestion(id: UUID) {
        guard let index = data.doctorQuestions.firstIndex(where: { $0.id == id }) else { return }
        data.doctorQuestions[index].isAsked.toggle()
        save()
    }

    func deleteDoctorQuestion(id: UUID) {
        data.doctorQuestions.removeAll { $0.id == id }
        save()
    }

    // MARK: - Birth plan

    func updateBirthPlan(_ birthPlan: BirthPlan) {
        data.birthPlan = birthPlan
        save()
    }

    // MARK: - Export

    func exportJSON() -> Data? {
        ExportService.jsonData(from: data)
    }

    func exportCSV() -> String {
        ExportService.csvString(from: data)
    }

    // MARK: - Delete everything

    /// Back to a clean slate: onboarding runs again, all reminders are
    /// cancelled. Irreversible — the UI must confirm before calling.
    func deleteAllData() {
        for appointment in data.appointments {
            NotificationService.cancelAppointmentReminder(id: appointment.id)
        }
        NotificationService.cancelDailyReminder()
        data = .empty
        save()
    }
}
