// CommunityView.swift — Community, honestly: Flow has no forum, no
// groups, and no account, and this tab does not pretend otherwise.
// It holds the real local functions for sharing the journey with
// people she chooses: a shareable journey summary, a partner/family
// share card, questions for her provider, appointments, and the
// due-month countdown. Nothing leaves the device unless she taps
// Share and picks where it goes.

import SwiftUI

struct CommunityView: View {
    @Environment(PregnancyStore.self) private var store

    private var profile: Profile { store.profile ?? Profile(dueDate: Date()) }

    private var age: (weeks: Int, days: Int) {
        PregnancyLogic.gestationalAge(dueDate: profile.dueDate, on: Date())
    }

    private var week: Int { PregnancyLogic.clampedWeek(age.weeks) }
    private var info: WeekInfo { PregnancyLogic.weekInfo(forWeeks: week) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    SeaBannerView(
                        title: "Community",
                        subtitle: "Share your journey with people you choose. No forum, no account — nothing leaves this device unless you tap Share.",
                        systemImage: "person.2.fill"
                    )

                    SeaSceneView(
                        week: week,
                        lengthCm: info.lengthCm,
                        progress: PregnancyLogic.progressFraction(
                            dueDate: profile.dueDate, on: Date()
                        ),
                        tideTrigger: 0,
                        compact: true,
                        accessibilityLabelText: "Your inner sea at week \(week), ready to share with family if you choose."
                    )

                    dueMonthCard
                    shareCard
                    communityLink(
                        title: "Questions for my provider",
                        detail: "Notes to bring to your next visit",
                        systemImage: "questionmark.bubble.fill"
                    ) { DoctorQuestionsView() }
                    communityLink(
                        title: "Appointments",
                        detail: nextAppointmentDetail,
                        systemImage: "calendar"
                    ) { AppointmentsView() }

                    DisclaimerFooter()
                }
                .padding()
                .padding(.bottom, 24)
            }
            .seaScreenBackground()
            .navigationTitle("Community")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: Due-month countdown

    private var dueMonthCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Due in \(profile.dueDate.formatted(.dateTime.month(.wide).year()))")
                .font(.headline)
            Text(countdownText)
                .font(.title3.bold())
                .monospacedDigit()
            Text("\(age.weeks) weeks, \(age.days) \(age.days == 1 ? "day" : "days") pregnant · \(PregnancyLogic.trimesterLabel(weeks: age.weeks)) · due \(profile.dueDate.formatted(date: .abbreviated, time: .omitted))")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            ProgressView(value: PregnancyLogic.progressFraction(dueDate: profile.dueDate, on: Date()))
                .tint(SeaPalette.teal)
                .accessibilityLabel("Pregnancy progress")
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SeaPalette.foam.opacity(0.55),
                    in: RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }

    private var countdownText: String {
        let days = PregnancyLogic.daysUntilDue(dueDate: profile.dueDate, on: Date())
        switch days {
        case 0: return "Your due date is today"
        case 1: return "1 day to your due date"
        case 2...: return "\(days) days to your due date"
        case -1: return "1 day past your due date — this is common"
        default: return "\(-days) days past your due date — this is common"
        }
    }

    private var nextAppointmentDetail: String {
        if let next = store.nextAppointment {
            let title = next.title.isEmpty ? "Appointment" : next.title
            return "Next: \(title), \(next.date.formatted(date: .abbreviated, time: .shortened))"
        }
        return "Add antenatal appointments with optional reminders"
    }

    // MARK: Share card (partner / family)

    private var shareText: String {
        let nickname = profile.babyNickname
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let subject = nickname.isEmpty ? "Our baby" : nickname
        return """
        \(subject) is \(age.weeks) weeks, \(age.days) \(age.days == 1 ? "day" : "days") along — \
        about the size of a \(info.fruit) \
        (\(PregnancyLogic.lengthString(cm: info.lengthCm, units: profile.units))).
        Due \(profile.dueDate.formatted(date: .abbreviated, time: .omitted)) — \(countdownText.lowercased()).
        Shared from Flow, my pregnancy companion.
        """
    }

    private var shareCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Share with partner or family")
                .font(.headline)
            Text(shareText)
                .font(.body)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(SeaPalette.pearl.opacity(0.7),
                            in: RoundedRectangle(cornerRadius: 16))
            ShareLink(item: shareText) {
                Label("Share journey summary", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(SeaPrimaryButtonStyle())
            Text("You choose who receives it, every time. Flow has no account and posts nothing for you.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SeaPalette.foam.opacity(0.55),
                    in: RoundedRectangle(cornerRadius: 20))
    }

    private func communityLink<Destination: View>(
        title: String, detail: String, systemImage: String,
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            HStack(spacing: 12) {
                ShellLabelView(title: title, detail: detail, systemImage: systemImage)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(SeaPalette.teal)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background(SeaPalette.foam.opacity(0.72),
                        in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title). \(detail)")
    }
}

// MARK: - Appointments (home: Community; shortcut from Tools)

/// Appointments CRUD, moved here from More so Community holds the
/// people-and-visits functions. Tools links here as a shortcut; this
/// is the one home. Add/edit sheet, reminders, delete with undo.
struct AppointmentsView: View {
    @Environment(PregnancyStore.self) private var store

    @State private var showingAddAppointment = false
    @State private var editingAppointment: Appointment?
    @State private var statusMessage: String?
    @State private var lastDeletedAppointment: Appointment?
    @State private var actionCount = 0

    private var pastAppointments: [Appointment] {
        store.data.appointments
            .filter { $0.date < Date() }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        List {
            Section {
                SeaBannerView(
                    title: "Appointments",
                    subtitle: "Antenatal visits, kept on this device with optional reminders",
                    systemImage: "calendar.badge.clock"
                )
                .seaRow()
            }

            if let statusMessage {
                Section {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(SeaPalette.teal)
                            .accessibilityHidden(true)
                        Text(statusMessage)
                            .font(.subheadline)
                        Spacer(minLength: 0)
                        if let deleted = lastDeletedAppointment {
                            Button("Undo") {
                                store.addAppointment(deleted)
                                scheduleReminderIfNeeded(for: deleted)
                                lastDeletedAppointment = nil
                                self.statusMessage = "Appointment restored."
                            }
                            .font(.subheadline.weight(.semibold))
                            .frame(minWidth: 44, minHeight: 44)
                        }
                    }
                    .seaRow()
                }
            }

            Section("Appointments") {
                if store.upcomingAppointments.isEmpty && pastAppointments.isEmpty {
                    SeaEmptyStateView(
                        title: "No appointments yet",
                        message: "Add your next antenatal appointment to keep it here with an optional reminder."
                    )
                    .seaRow()
                }

                ForEach(store.upcomingAppointments) { appointment in
                    appointmentRow(appointment)
                }

                if !pastAppointments.isEmpty {
                    ForEach(pastAppointments) { appointment in
                        appointmentRow(appointment)
                            .foregroundStyle(.secondary)
                    }
                }

                Button {
                    showingAddAppointment = true
                } label: {
                    Label("Add appointment", systemImage: "plus.circle")
                        .frame(minHeight: 44)
                }
            }

            Section {
                DisclaimerFooter()
            }
        }
        .listStyle(.insetGrouped)
        .seaScreenBackground()
        .sensoryFeedback(.success, trigger: actionCount)
        .navigationTitle("Appointments")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddAppointment) {
            AppointmentEditorSheet(appointment: nil) { appointment in
                store.addAppointment(appointment)
                scheduleReminderIfNeeded(for: appointment)
                statusMessage = "Appointment added."
                lastDeletedAppointment = nil
                actionCount += 1
            }
        }
        .sheet(item: $editingAppointment) { appointment in
            AppointmentEditorSheet(appointment: appointment) { updated in
                store.updateAppointment(updated)
                scheduleReminderIfNeeded(for: updated)
                statusMessage = "Appointment updated."
                lastDeletedAppointment = nil
                actionCount += 1
            }
        }
    }

    private func appointmentRow(_ appointment: Appointment) -> some View {
        Button {
            editingAppointment = appointment
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(appointment.title.isEmpty ? "Appointment" : appointment.title)
                    .font(.body)
                    .foregroundStyle(.primary)
                Text(appointmentDetail(appointment))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            "\(appointment.title.isEmpty ? "Appointment" : appointment.title), \(appointmentDetail(appointment))"
        )
        .accessibilityHint("Double tap to edit")
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                deleteAppointment(appointment)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .contextMenu {
            Button {
                editingAppointment = appointment
            } label: {
                Label("Edit", systemImage: "pencil")
            }
            Button(role: .destructive) {
                deleteAppointment(appointment)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private func deleteAppointment(_ appointment: Appointment) {
        NotificationService.cancelAppointmentReminder(id: appointment.id)
        lastDeletedAppointment = appointment
        store.deleteAppointment(id: appointment.id)
        statusMessage = "Appointment deleted."
    }

    private func appointmentDetail(_ appointment: Appointment) -> String {
        var parts = [appointment.date.formatted(.dateTime.weekday(.abbreviated).month().day().hour().minute())]
        if !appointment.provider.isEmpty { parts.append(appointment.provider) }
        if !appointment.location.isEmpty { parts.append(appointment.location) }
        return parts.joined(separator: " · ")
    }

    private func scheduleReminderIfNeeded(for appointment: Appointment) {
        if appointment.reminderEnabled {
            Task { await NotificationService.scheduleAppointmentReminder(appointment) }
        } else {
            NotificationService.cancelAppointmentReminder(id: appointment.id)
        }
    }
}

// MARK: - Sea row framing (file-local, as in Tools/More)

private extension View {
    func seaRow() -> some View {
        self
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
    }
}
