// NotificationService.swift — optional local reminders.
//
// Everything is on-device via UNUserNotificationCenter; there is no
// push server. Identifiers are stable so re-scheduling replaces the
// previous request instead of stacking duplicates, and cancelling is
// always safe to call even if nothing was scheduled.

import Foundation
import UserNotifications

enum NotificationService {

    private static let dailyReminderID = "pregnancy-tracker.daily-reminder"

    private static func appointmentReminderID(for id: UUID) -> String {
        "pregnancy-tracker.appointment.\(id.uuidString)"
    }

    /// Returns true when notifications are authorised (or already were).
    /// Only prompts when the user has not been asked yet.
    static func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined:
            return (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        default:
            return false
        }
    }

    /// Repeating daily log reminder at the given time. Asks for
    /// permission first if needed; silently does nothing if refused,
    /// since the profile toggle remains the user's record of intent.
    static func scheduleDailyReminder(hour: Int, minute: Int) async {
        guard await requestAuthorization() else { return }

        let content = UNMutableNotificationContent()
        content.title = "Pregnancy Tracker"
        content.body = "A minute to log today — symptoms, mood, water, sleep."
        content.sound = .default

        var components = DateComponents()
        components.hour = min(23, max(0, hour))
        components.minute = min(59, max(0, minute))
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: dailyReminderID,
                                            content: content,
                                            trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    static func cancelDailyReminder() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [dailyReminderID])
    }

    /// One reminder per appointment: a day before if that is still in
    /// the future, otherwise an hour before, otherwise none. Any
    /// previously scheduled reminder for this appointment is replaced,
    /// so edits and disabling the toggle both take effect.
    static func scheduleAppointmentReminder(_ appointment: Appointment) async {
        cancelAppointmentReminder(id: appointment.id)
        guard appointment.reminderEnabled else { return }

        let now = Date()
        let dayBefore = appointment.date.addingTimeInterval(-24 * 60 * 60)
        let hourBefore = appointment.date.addingTimeInterval(-60 * 60)
        let fireDate: Date
        if dayBefore > now {
            fireDate = dayBefore
        } else if hourBefore > now {
            fireDate = hourBefore
        } else {
            return
        }

        guard await requestAuthorization() else { return }

        let content = UNMutableNotificationContent()
        content.title = appointment.title.isEmpty ? "Appointment" : appointment.title
        let details = [appointment.provider, appointment.location]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let when = appointment.date.formatted(date: .abbreviated, time: .shortened)
        content.body = details.isEmpty
            ? when
            : "\(when) · \(details.joined(separator: " · "))"
        content.sound = .default

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: appointmentReminderID(for: appointment.id),
            content: content,
            trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    static func cancelAppointmentReminder(id: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [appointmentReminderID(for: id)])
    }
}
