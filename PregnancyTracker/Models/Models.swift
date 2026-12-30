// Models.swift — Pregnancy Tracker data model.
//
// Production app: there is deliberately NO sample/demo data anywhere in
// this file. A fresh install starts from `AppData.empty` and only ever
// contains what the user entered, plus the editable checklist starter
// templates seeded once when onboarding completes.
//
// Everything is Codable and stored on-device only (see PregnancyStore).
// No SwiftUI here — presentation mapping (e.g. ColorScheme) belongs to
// the UI layer so the model stays testable in isolation.

import Foundation

// MARK: - Enums

enum UnitSystem: String, Codable, CaseIterable, Identifiable {
    case metric
    case imperial

    var id: String { rawValue }

    var label: String {
        switch self {
        case .metric: return "Metric (kg, cm)"
        case .imperial: return "Imperial (lb, in)"
        }
    }
}

enum AppearanceMode: String, Codable, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    /// Day-and-night labels. Raw values stay system/light/dark so
    /// existing saved profiles decode unchanged: system is now Auto
    /// (day sea by day, night sea by night, by the local clock).
    var label: String {
        switch self {
        case .system: return "Auto"
        case .light: return "Day"
        case .dark: return "Night"
        }
    }

    var detail: String {
        switch self {
        case .system: return "Day sea in the day, night sea at night, by your clock"
        case .light: return "Always the bright day sea"
        case .dark: return "Always the bioluminescent night sea"
        }
    }
}

enum Mood: String, Codable, CaseIterable, Identifiable {
    case rough
    case low
    case okay
    case good
    case great

    var id: String { rawValue }

    var label: String {
        switch self {
        case .rough: return "Rough"
        case .low: return "Low"
        case .okay: return "Okay"
        case .good: return "Good"
        case .great: return "Great"
        }
    }

    var systemImage: String {
        switch self {
        case .rough: return "cloud.rain.fill"
        case .low: return "cloud.fill"
        case .okay: return "equal.circle"
        case .good: return "sun.max"
        case .great: return "sun.max.fill"
        }
    }
}

/// Symptoms the user can tick in a daily log. Descriptive only — the app
/// never interprets these or suggests a diagnosis.
enum Symptom: String, Codable, CaseIterable, Identifiable {
    case nausea
    case fatigue
    case headache
    case backPain
    case heartburn
    case swelling
    case cramping
    case insomnia
    case moodSwings
    case appetiteChange
    case breastTenderness
    case roundLigamentPain

    var id: String { rawValue }

    var label: String {
        switch self {
        case .nausea: return "Nausea"
        case .fatigue: return "Fatigue"
        case .headache: return "Headache"
        case .backPain: return "Back pain"
        case .heartburn: return "Heartburn"
        case .swelling: return "Swelling"
        case .cramping: return "Cramping"
        case .insomnia: return "Trouble sleeping"
        case .moodSwings: return "Mood swings"
        case .appetiteChange: return "Appetite change"
        case .breastTenderness: return "Breast tenderness"
        case .roundLigamentPain: return "Round ligament pain"
        }
    }
}

enum ChecklistKind: String, Codable, CaseIterable, Identifiable {
    case hospitalBag
    case nursery
    case todo

    var id: String { rawValue }

    var label: String {
        switch self {
        case .hospitalBag: return "Hospital bag"
        case .nursery: return "Nursery"
        case .todo: return "To do"
        }
    }

    var systemImage: String {
        switch self {
        case .hospitalBag: return "bag"
        case .nursery: return "bed.double"
        case .todo: return "checklist"
        }
    }
}

// MARK: - Profile

struct Profile: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var babyNickname: String
    var dueDate: Date
    /// First day of last menstrual period, if the user knows / entered it.
    var lmpDate: Date?
    var isFirstPregnancy: Bool
    var units: UnitSystem
    var appearance: AppearanceMode
    var reminderEnabled: Bool
    var reminderHour: Int
    var reminderMinute: Int
    var createdAt: Date

    init(id: UUID = UUID(),
         name: String = "",
         babyNickname: String = "",
         dueDate: Date,
         lmpDate: Date? = nil,
         isFirstPregnancy: Bool = true,
         units: UnitSystem = .metric,
         appearance: AppearanceMode = .system,
         reminderEnabled: Bool = false,
         reminderHour: Int = 9,
         reminderMinute: Int = 0,
         createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.babyNickname = babyNickname
        self.dueDate = dueDate
        self.lmpDate = lmpDate
        self.isFirstPregnancy = isFirstPregnancy
        self.units = units
        self.appearance = appearance
        self.reminderEnabled = reminderEnabled
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
        self.createdAt = createdAt
    }
}

// MARK: - Daily log

/// One entry per calendar day (enforced by PregnancyStore.upsertLog).
/// `date` is stored as the start of that day. Optional fields mean
/// "not recorded" — never treat nil as zero in the UI.
struct DailyLog: Codable, Identifiable, Equatable {
    var id: UUID
    var date: Date
    var symptoms: [Symptom]
    var mood: Mood?
    /// 1 (drained) … 5 (full of energy), nil = not recorded.
    var energy: Int?
    var sleepHours: Double?
    var waterGlasses: Int
    var weightKg: Double?
    var systolic: Int?
    var diastolic: Int?
    var tookVitamins: Bool
    var journal: String

    init(id: UUID = UUID(),
         date: Date,
         symptoms: [Symptom] = [],
         mood: Mood? = nil,
         energy: Int? = nil,
         sleepHours: Double? = nil,
         waterGlasses: Int = 0,
         weightKg: Double? = nil,
         systolic: Int? = nil,
         diastolic: Int? = nil,
         tookVitamins: Bool = false,
         journal: String = "") {
        self.id = id
        self.date = date
        self.symptoms = symptoms
        self.mood = mood
        self.energy = energy
        self.sleepHours = sleepHours
        self.waterGlasses = waterGlasses
        self.weightKg = weightKg
        self.systolic = systolic
        self.diastolic = diastolic
        self.tookVitamins = tookVitamins
        self.journal = journal
    }
}

// MARK: - Kick counting

struct KickSession: Codable, Identifiable, Equatable {
    var id: UUID
    var startedAt: Date
    var endedAt: Date?
    var kickTimes: [Date]

    init(id: UUID = UUID(),
         startedAt: Date = Date(),
         endedAt: Date? = nil,
         kickTimes: [Date] = []) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.kickTimes = kickTimes
    }

    var count: Int { kickTimes.count }

    /// Elapsed seconds; for a session still running, measured to `now`.
    func durationSeconds(at now: Date = Date()) -> Double {
        max(0, (endedAt ?? now).timeIntervalSince(startedAt))
    }

    /// Seconds from session start to the 10th kick, if reached.
    /// Purely descriptive — the app sets no target or threshold.
    var timeToTenthKickSeconds: Double? {
        let sorted = kickTimes.sorted()
        guard sorted.count >= 10 else { return nil }
        return max(0, sorted[9].timeIntervalSince(startedAt))
    }
}

// MARK: - Contractions

struct Contraction: Codable, Identifiable, Equatable {
    var id: UUID
    var startedAt: Date
    var endedAt: Date?

    init(id: UUID = UUID(), startedAt: Date = Date(), endedAt: Date? = nil) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
    }

    /// Elapsed seconds; for a contraction still running, measured to `now`.
    func durationSeconds(at now: Date = Date()) -> Double {
        max(0, (endedAt ?? now).timeIntervalSince(startedAt))
    }
}

struct ContractionSession: Codable, Identifiable, Equatable {
    var id: UUID
    var startedAt: Date
    var contractions: [Contraction]

    init(id: UUID = UUID(),
         startedAt: Date = Date(),
         contractions: [Contraction] = []) {
        self.id = id
        self.startedAt = startedAt
        self.contractions = contractions
    }
}

// MARK: - Appointments

struct Appointment: Codable, Identifiable, Equatable {
    var id: UUID
    var title: String
    var provider: String
    var location: String
    var date: Date
    var notes: String
    var reminderEnabled: Bool

    init(id: UUID = UUID(),
         title: String = "",
         provider: String = "",
         location: String = "",
         date: Date = Date(),
         notes: String = "",
         reminderEnabled: Bool = true) {
        self.id = id
        self.title = title
        self.provider = provider
        self.location = location
        self.date = date
        self.notes = notes
        self.reminderEnabled = reminderEnabled
    }
}

// MARK: - Checklists, names, questions

struct ChecklistItem: Codable, Identifiable, Equatable {
    var id: UUID
    var kind: ChecklistKind
    var title: String
    var isDone: Bool
    /// Ordering within its kind; lower comes first.
    var sortOrder: Int

    init(id: UUID = UUID(),
         kind: ChecklistKind,
         title: String,
         isDone: Bool = false,
         sortOrder: Int = 0) {
        self.id = id
        self.kind = kind
        self.title = title
        self.isDone = isDone
        self.sortOrder = sortOrder
    }
}

struct BabyName: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var note: String
    var isFavorite: Bool

    init(id: UUID = UUID(), name: String, note: String = "", isFavorite: Bool = false) {
        self.id = id
        self.name = name
        self.note = note
        self.isFavorite = isFavorite
    }
}

struct DoctorQuestion: Codable, Identifiable, Equatable {
    var id: UUID
    var text: String
    var isAsked: Bool
    var createdAt: Date

    init(id: UUID = UUID(), text: String, isAsked: Bool = false, createdAt: Date = Date()) {
        self.id = id
        self.text = text
        self.isAsked = isAsked
        self.createdAt = createdAt
    }
}

// MARK: - Birth plan

/// Free-text preferences the user writes themselves. Every field starts
/// empty; nothing is pre-filled or suggested as a medical choice.
struct BirthPlan: Codable, Equatable {
    var supportPerson: String = ""
    var birthPlace: String = ""
    var painRelief: String = ""
    var environment: String = ""
    var feedingPlan: String = ""
    var otherWishes: String = ""

    init(supportPerson: String = "",
         birthPlace: String = "",
         painRelief: String = "",
         environment: String = "",
         feedingPlan: String = "",
         otherWishes: String = "") {
        self.supportPerson = supportPerson
        self.birthPlace = birthPlace
        self.painRelief = painRelief
        self.environment = environment
        self.feedingPlan = feedingPlan
        self.otherWishes = otherWishes
    }

    var isEmpty: Bool {
        [supportPerson, birthPlace, painRelief, environment, feedingPlan, otherWishes]
            .allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    /// Plain-text version for sharing/printing. Only sections the user
    /// actually filled in are included.
    var summaryText: String {
        let sections: [(String, String)] = [
            ("Support person", supportPerson),
            ("Birth place", birthPlace),
            ("Pain relief", painRelief),
            ("Environment", environment),
            ("Feeding plan", feedingPlan),
            ("Other wishes", otherWishes),
        ]
        var lines = ["My birth plan"]
        for (heading, value) in sections {
            let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            lines.append("")
            lines.append(heading)
            lines.append(trimmed)
        }
        return lines.joined(separator: "\n")
    }
}

// MARK: - Whole-app data

struct AppData: Codable, Equatable {
    var profile: Profile?
    var logs: [DailyLog]
    var kickSessions: [KickSession]
    var contractionSessions: [ContractionSession]
    var appointments: [Appointment]
    var checklistItems: [ChecklistItem]
    var babyNames: [BabyName]
    var doctorQuestions: [DoctorQuestion]
    var birthPlan: BirthPlan
    var hasCompletedOnboarding: Bool

    init(profile: Profile? = nil,
         logs: [DailyLog] = [],
         kickSessions: [KickSession] = [],
         contractionSessions: [ContractionSession] = [],
         appointments: [Appointment] = [],
         checklistItems: [ChecklistItem] = [],
         babyNames: [BabyName] = [],
         doctorQuestions: [DoctorQuestion] = [],
         birthPlan: BirthPlan = BirthPlan(),
         hasCompletedOnboarding: Bool = false) {
        self.profile = profile
        self.logs = logs
        self.kickSessions = kickSessions
        self.contractionSessions = contractionSessions
        self.appointments = appointments
        self.checklistItems = checklistItems
        self.babyNames = babyNames
        self.doctorQuestions = doctorQuestions
        self.birthPlan = birthPlan
        self.hasCompletedOnboarding = hasCompletedOnboarding
    }

    /// The one and only starting state: no profile, no entries, onboarding
    /// not done. There is no demo/sample variant.
    static var empty: AppData { AppData() }

    /// Starter checklist templates. These are generic packing/prep lists,
    /// seeded ONLY when onboarding completes (see PregnancyStore), and are
    /// fully editable and deletable like anything the user adds.
    static func defaultChecklistItems() -> [ChecklistItem] {
        let hospitalBag = [
            "Photo ID and insurance / clinic card",
            "Birth plan, if you have one written",
            "Comfortable clothes for labour",
            "Change of clothes to go home in",
            "Toiletries, lip balm, hair ties",
            "Phone charger (long cable)",
            "Snacks and a water bottle",
            "Going-home outfit for baby, plus a spare",
            "Blanket and hat for baby",
            "Nappies / diapers and wipes",
            "Car seat fitted, if you drive",
            "Change of clothes for support person",
            "List of people to message",
            "Pillow from home (optional)",
        ]
        let nursery = [
            "Safe sleep space (cot / bassinet)",
            "Fitted sheets for the sleep space",
            "Nappies / diapers and wipes",
            "Baby clothes in newborn and 0–3 month sizes",
            "Blankets / sleep sacks",
            "Feeding supplies for your feeding plan",
            "Changing mat or changing area",
            "Baby bath or bath support",
            "Thermometer",
            "Night light",
        ]
        let todo = [
            "Book antenatal appointments",
            "Ask about screening tests and scans",
            "Choose a hospital / birth place",
            "Plan how you will get there",
            "Arrange time off work, if applicable",
            "Pack the hospital bag",
            "Wash baby clothes and bedding",
            "Save day and night contact numbers",
        ]

        func items(_ kind: ChecklistKind, _ titles: [String]) -> [ChecklistItem] {
            titles.enumerated().map { index, title in
                ChecklistItem(kind: kind, title: title, isDone: false, sortOrder: index)
            }
        }
        return items(.hospitalBag, hospitalBag)
            + items(.nursery, nursery)
            + items(.todo, todo)
    }
}
