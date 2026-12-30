// MoreView.swift — Flow's shore cabin: profile, settings,
// data export/deletion, and about/privacy/disclaimer/warning signs.
//
// The cabin sits on the shore of the inner sea — sea banner, sea scene,
// and sea background framing — while the work itself stays plain native
// forms with plain names: More, Profile, Settings, Your
// data, About. No riddle labels, and never a bare grouped list alone.
//
// Native iOS (HIG, Operate mode): system controls, sheets with
// Cancel/Done, Dynamic Type, SF Symbols, 44pt+ targets, Reduce Motion
// and VoiceOver throughout. Medical safety copy is unchanged.

import SwiftUI

struct MoreView: View {
    @Environment(PregnancyStore.self) private var store

    @State private var showingDeleteConfirmation = false
    @State private var exportJSONURL: URL?
    @State private var exportCSVURL: URL?
    @State private var statusMessage: String?
    @State private var statusIsError = false
    @State private var actionCount = 0

    private var profile: Profile { store.profile ?? Profile(dueDate: Date()) }

    private var week: Int {
        PregnancyLogic.clampedWeek(
            PregnancyLogic.gestationalAge(dueDate: profile.dueDate, on: Date()).weeks
        )
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    SeaBannerView(
                        title: "More",
                        subtitle: "The shore cabin — profile, settings, and your data, kept tidy",
                        systemImage: "house.fill"
                    )
                    .seaRow()

                    SeaSceneView(
                        week: week,
                        lengthCm: PregnancyLogic.weekInfo(forWeeks: week).lengthCm,
                        progress: PregnancyLogic.progressFraction(
                            dueDate: profile.dueDate, on: Date()
                        ),
                        tideTrigger: 0,
                        compact: true,
                        accessibilityLabelText: "The shore of the inner sea at week \(week), where the cabin keeps your appointments and settings."
                    )
                    .seaRow()
                }

                if let statusMessage {
                    Section {
                        MoreStatusBannerView(
                            message: statusMessage,
                            isError: statusIsError
                        )
                        .seaRow()
                    }
                }

                profileSection
                settingsSection
                dataSection
                aboutSection

                Section {
                    DisclaimerFooter()
                }
            }
            .listStyle(.insetGrouped)
            .seaScreenBackground()
            .sensoryFeedback(.success, trigger: actionCount)
            .navigationTitle("More")
            .onAppear(perform: refreshExports)
            .alert("Delete all data?", isPresented: $showingDeleteConfirmation) {
                Button("Delete everything", role: .destructive) {
                    NotificationService.cancelDailyReminder()
                    for appointment in store.data.appointments {
                        NotificationService.cancelAppointmentReminder(id: appointment.id)
                    }
                    store.deleteAllData()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This permanently deletes your profile, logs, sessions, appointments, checklists, names, questions, and birth plan from this device. This cannot be undone. Export first if you want a copy.")
            }
        }
    }

    // MARK: - Profile

    @ViewBuilder
    private var profileSection: some View {
        Section("Profile") {
            NavigationLink {
                ProfileEditView()
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Label(
                        profile.name.isEmpty ? "Your profile" : profile.name,
                        systemImage: "person.crop.circle"
                    )
                    .layoutPriority(1)
                    Spacer(minLength: 8)
                    Text(profile.dueDate, format: .dateTime.month().day().year())
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.trailing)
                }
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
        }
    }

    // MARK: - Settings

    @ViewBuilder
    private var settingsSection: some View {
        Section {
            // Stacked, full-width controls: the label gets the whole row
            // width and the choices sit under it, so text can never be
            // squeezed into a narrow column and wrap letter-by-letter
            // (the vertical-text error) at any Dynamic Type size.
            VStack(alignment: .leading, spacing: 8) {
                Label("Day and night", systemImage: "sun.and.horizon.fill")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Picker("Day and night", selection: appearanceBinding) {
                    ForEach(AppearanceMode.allCases, id: \.self) { mode in
                        Text(mode.label).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                Text(profile.appearance.detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 8) {
                Label("Units", systemImage: "ruler")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Picker("Units", selection: unitsBinding) {
                    Text("Metric").tag(UnitSystem.metric)
                    Text("Imperial").tag(UnitSystem.imperial)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                Text(profile.units == .metric ? "Kilograms and centimetres" : "Pounds and inches")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .padding(.vertical, 4)

            Toggle(isOn: reminderEnabledBinding) {
                Label("Daily reminder", systemImage: "bell")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)

            if profile.reminderEnabled {
                DatePicker(
                    selection: reminderTimeBinding,
                    displayedComponents: .hourAndMinute
                ) {
                    Label("Reminder time", systemImage: "clock")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
        } header: {
            Text("Settings")
        } footer: {
            Text("Auto follows your clock: day sea from 6 in the morning, night sea from 7 in the evening. It does not use your location. Reminders are scheduled locally on this device.")
        }
    }

    private var appearanceBinding: Binding<AppearanceMode> {
        Binding(
            get: { profile.appearance },
            set: { newValue in
                var updated = profile
                updated.appearance = newValue
                store.updateProfile(updated)
            }
        )
    }

    private var unitsBinding: Binding<UnitSystem> {
        Binding(
            get: { profile.units },
            set: { newValue in
                var updated = profile
                updated.units = newValue
                store.updateProfile(updated)
            }
        )
    }

    private var reminderEnabledBinding: Binding<Bool> {
        Binding(
            get: { profile.reminderEnabled },
            set: { enabled in
                var updated = profile
                updated.reminderEnabled = enabled
                store.updateProfile(updated)
                if enabled {
                    Task {
                        _ = await NotificationService.requestAuthorization()
                        await NotificationService.scheduleDailyReminder(
                            hour: updated.reminderHour,
                            minute: updated.reminderMinute
                        )
                    }
                } else {
                    NotificationService.cancelDailyReminder()
                }
            }
        )
    }

    private var reminderTimeBinding: Binding<Date> {
        Binding(
            get: {
                Calendar.current.date(
                    bySettingHour: profile.reminderHour,
                    minute: profile.reminderMinute,
                    second: 0,
                    of: Date()
                ) ?? Date()
            },
            set: { newValue in
                let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                var updated = profile
                updated.reminderHour = components.hour ?? 9
                updated.reminderMinute = components.minute ?? 0
                store.updateProfile(updated)
                Task {
                    await NotificationService.scheduleDailyReminder(
                        hour: updated.reminderHour,
                        minute: updated.reminderMinute
                    )
                }
            }
        )
    }

    // MARK: - Data

    @ViewBuilder
    private var dataSection: some View {
        Section {
            if let exportJSONURL {
                ShareLink(item: exportJSONURL) {
                    Label("Export data (JSON)", systemImage: "square.and.arrow.up")
                        .frame(minHeight: 44)
                }
            }
            if let exportCSVURL {
                ShareLink(item: exportCSVURL) {
                    Label("Export logs (CSV)", systemImage: "tablecells")
                        .frame(minHeight: 44)
                }
            }
            Button {
                refreshExports()
                if exportJSONURL != nil && exportCSVURL != nil {
                    statusMessage = "Export files are ready to share."
                    statusIsError = false
                    actionCount += 1
                }
            } label: {
                Label("Refresh export files", systemImage: "arrow.clockwise")
                    .frame(minHeight: 44)
            }

            Button(role: .destructive) {
                showingDeleteConfirmation = true
            } label: {
                Label("Delete all data", systemImage: "trash")
                    .frame(minHeight: 44)
            }
        } header: {
            Text("Your data")
        } footer: {
            Text("Everything is stored only on this device. Exports contain your full record — share them only with people you trust.")
        }
    }

    private func refreshExports() {
        if let json = store.exportJSON() {
            exportJSONURL = ExportService.temporaryFileURL(
                filename: "flow-export.json",
                contents: json
            )
        } else {
            exportJSONURL = nil
        }
        exportCSVURL = ExportService.temporaryFileURL(
            filename: "flow-logs.csv",
            contents: Data(store.exportCSV().utf8)
        )
        if exportJSONURL == nil || exportCSVURL == nil {
            statusMessage = "Export files could not be prepared. Try Refresh export files again."
            statusIsError = true
        }
    }

    // MARK: - About

    @ViewBuilder
    private var aboutSection: some View {
        Section("About") {
            NavigationLink {
                PrivacyView()
            } label: {
                Label("Privacy", systemImage: "hand.raised")
                    .frame(minHeight: 44)
            }
            NavigationLink {
                WarningSignsView()
            } label: {
                Label("When to seek care promptly", systemImage: "exclamationmark.triangle")
                    .frame(minHeight: 44)
            }
            NavigationLink {
                DisclaimerView()
            } label: {
                Label("Medical disclaimer", systemImage: "info.circle")
                    .frame(minHeight: 44)
            }
            HStack(spacing: 12) {
                Text("App").layoutPriority(1)
                Spacer(minLength: 8)
                Text("Flow").foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            HStack(spacing: 12) {
                Text("Version").layoutPriority(1)
                Spacer(minLength: 8)
                Text(appVersion).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        }
    }

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

/// Success / error line after actions on this screen, with optional undo.
private struct MoreStatusBannerView: View {
    let message: String
    let isError: Bool
    var undoTitle: String? = nil
    var onUndo: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: isError ? "exclamationmark.circle.fill" : "checkmark.circle.fill")
                .foregroundStyle(isError ? Color.red : SeaPalette.teal)
                .accessibilityHidden(true)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(SeaPalette.ink)
            Spacer(minLength: 0)
            if let undoTitle, let onUndo {
                Button(undoTitle) { onUndo() }
                    .font(.subheadline.weight(.semibold))
                    .frame(minWidth: 44, minHeight: 44)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            (isError ? Color.red.opacity(0.12) : SeaPalette.lagoon.opacity(0.22)),
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Appointment editor

struct AppointmentEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    let existing: Appointment?
    let onSave: (Appointment) -> Void

    @State private var title: String
    @State private var provider: String
    @State private var location: String
    @State private var date: Date
    @State private var notes: String
    @State private var reminderEnabled: Bool

    init(appointment: Appointment?, onSave: @escaping (Appointment) -> Void) {
        self.existing = appointment
        self.onSave = onSave
        _title = State(initialValue: appointment?.title ?? "")
        _provider = State(initialValue: appointment?.provider ?? "")
        _location = State(initialValue: appointment?.location ?? "")
        _date = State(initialValue: appointment?.date ?? Date().addingTimeInterval(7 * 24 * 60 * 60))
        _notes = State(initialValue: appointment?.notes ?? "")
        _reminderEnabled = State(initialValue: appointment?.reminderEnabled ?? true)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SeaBannerView(
                        title: existing == nil ? "Add appointment" : "Edit appointment",
                        subtitle: "Kept in the shore cabin, with an optional reminder",
                        systemImage: "calendar.badge.clock"
                    )
                    .seaRow()
                }
                Section {
                    TextField("Title", text: $title)
                    TextField("Provider", text: $provider)
                    TextField("Location", text: $location)
                }
                Section {
                    DatePicker("Date and time", selection: $date)
                    Toggle("Reminder", isOn: $reminderEnabled)
                }
                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 80)
                        .accessibilityLabel("Notes")
                }
            }
            .seaScreenBackground()
            .navigationTitle(existing == nil ? "Add appointment" : "Edit appointment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        var appointment = Appointment(
                            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                            provider: provider.trimmingCharacters(in: .whitespacesAndNewlines),
                            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
                            date: date,
                            notes: notes,
                            reminderEnabled: reminderEnabled
                        )
                        if let existing {
                            appointment.id = existing.id
                        }
                        onSave(appointment)
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Profile editor

private struct ProfileEditView: View {
    @Environment(PregnancyStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var babyNickname = ""
    @State private var dueDate = Date()
    @State private var isFirstPregnancy = false
    @State private var units: UnitSystem = .metric
    @State private var didLoad = false

    private var profile: Profile { store.profile ?? Profile(dueDate: Date()) }

    var body: some View {
        Form {
            Section {
                SeaBannerView(
                    title: "Profile",
                    subtitle: "Your details, kept on this device in Flow",
                    systemImage: "person.crop.circle"
                )
                .seaRow()
            }

            Section("About you") {
                TextField("Your name", text: $name)
                    .textContentType(.name)
                TextField("Baby's nickname (optional)", text: $babyNickname)
                Toggle("First pregnancy", isOn: $isFirstPregnancy)
            }

            Section("Pregnancy") {
                DatePicker("Due date", selection: $dueDate, displayedComponents: .date)
            }

            Section("Preferences") {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Units", systemImage: "ruler")
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Picker("Units", selection: $units) {
                        Text("Metric").tag(UnitSystem.metric)
                        Text("Imperial").tag(UnitSystem.imperial)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .padding(.vertical, 4)
            }
        }
        .seaScreenBackground()
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }
            }
        }
        .onAppear {
            guard !didLoad else { return }
            didLoad = true
            let profile = self.profile
            name = profile.name
            babyNickname = profile.babyNickname
            dueDate = profile.dueDate
            isFirstPregnancy = profile.isFirstPregnancy
            units = profile.units
        }
    }

    private func save() {
        var updated = profile
        updated.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        updated.babyNickname = babyNickname.trimmingCharacters(in: .whitespacesAndNewlines)
        updated.dueDate = dueDate
        updated.isFirstPregnancy = isFirstPregnancy
        updated.units = units
        store.updateProfile(updated)
        dismiss()
    }
}

// MARK: - About screens

private struct PrivacyView: View {
    var body: some View {
        List {
            Section {
                SeaBannerView(
                    title: "Privacy",
                    subtitle: "Flow keeps everything on this device",
                    systemImage: "hand.raised.fill"
                )
                .seaRow()
            }
            Section {
                Label("On-device only", systemImage: "iphone")
                Label("No account", systemImage: "person.crop.circle.badge.xmark")
                Label("No tracking or ads", systemImage: "hand.raised")
            }
            Section {
                Text("Everything you enter — profile, logs, sessions, appointments, checklists, names, questions, and your birth plan — is stored only on this device. Nothing is sent to a server, and there is no account to create.")
                Text("Your data leaves this device only if you export it yourself from More → Your data, or include it in a device backup you control. Deleting all data in the app, or deleting the app, removes the on-device copy.")
                Text("Notifications, if you turn them on, are scheduled locally on this device.")
            }
        }
        .listStyle(.insetGrouped)
        .seaScreenBackground()
        .navigationTitle("Privacy")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct WarningSignsView: View {
    private let signs = [
        "Vaginal bleeding",
        "Severe or persistent abdominal pain",
        "A noticeable change or reduction in your baby's usual movements",
        "Fluid leaking from the vagina",
        "Severe headache, vision changes, or sudden swelling",
        "Fever, or pain or burning when passing urine",
        "Regular painful contractions before your due date",
        "Thoughts of harming yourself"
    ]

    var body: some View {
        List {
            Section {
                SeaBannerView(
                    title: "When to seek care promptly",
                    subtitle: "Trust your instincts — this list is not complete",
                    systemImage: "exclamationmark.triangle.fill"
                )
                .seaRow()
            }
            Section {
                Text("Contact your provider, midwife, or local maternity unit promptly — or seek urgent care — if you notice any of the following. This list is not complete: trust your instincts and seek care whenever something feels wrong.")
            }
            Section("Seek care promptly for") {
                ForEach(signs, id: \.self) { sign in
                    Label(sign, systemImage: "exclamationmark.circle")
                        .frame(minHeight: 44)
                }
            }
            Section {
                Text("In an emergency, call your local emergency number. This app cannot assess symptoms and is not a substitute for medical care.")
            }
        }
        .listStyle(.insetGrouped)
        .seaScreenBackground()
        .navigationTitle("When to seek care")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct DisclaimerView: View {
    var body: some View {
        List {
            Section {
                SeaBannerView(
                    title: "Medical disclaimer",
                    subtitle: "General information and record-keeping in Flow",
                    systemImage: "info.circle.fill"
                )
                .seaRow()
            }
            Section {
                Text("This app provides general information and personal record-keeping tools. It is not medical advice and does not diagnose, treat, or monitor any condition.")
                Text("Week-by-week information, food guidance, and tool summaries are general and may not apply to you. Always follow the advice of your own doctor, midwife, or other qualified provider, and ask them about anything you record here — including blood pressure readings and movement or contraction patterns.")
                Text("If you are worried about yourself or your baby, contact your provider or seek urgent care rather than relying on this app.")
            }
        }
        .listStyle(.insetGrouped)
        .seaScreenBackground()
        .navigationTitle("Medical disclaimer")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Sea row framing

private extension View {
    /// Banner / scene / empty-state rows sit directly on the sea
    /// background instead of inside a grouped-list card.
    func seaRow() -> some View {
        self
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
    }
}
