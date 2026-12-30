import SwiftUI

/// First-run setup for Flow: entering the water at first light. A
/// short, plain-words flow — welcome, names, dates, preferences,
/// reminder, summary — with the sea scene and its growing pearl
/// carried through every step. No account; everything entered stays
/// on the device, and the app starts empty.
struct OnboardingView: View {
    @Environment(PregnancyStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum Step: Int, CaseIterable {
        case welcome, names, dates, details, reminders, summary
    }

    private enum DateBasis: String, CaseIterable {
        case dueDate = "Due date"
        case lmp = "Last period"
    }

    @State private var step: Step = .welcome
    @State private var name = ""
    @State private var babyNickname = ""
    @State private var dateBasis: DateBasis = .dueDate
    // Neutral starting points for the pickers; the user sets the real dates.
    @State private var dueDate = Calendar.current.date(byAdding: .day, value: 140, to: Date()) ?? Date()
    @State private var lmpDate = Calendar.current.date(byAdding: .day, value: -140, to: Date()) ?? Date()
    @State private var isFirstPregnancy = true
    @State private var units: UnitSystem = Locale.current.measurementSystem == .us ? .imperial : .metric
    @State private var reminderEnabled = false
    @State private var reminderTime = Calendar.current.date(
        bySettingHour: 9, minute: 0, second: 0, of: Date()
    ) ?? Date()

    var body: some View {
        NavigationStack {
            Group {
                switch step {
                case .welcome: welcomeStep
                case .names: namesStep
                case .dates: datesStep
                case .details: detailsStep
                case .reminders: remindersStep
                case .summary: summaryStep
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(step == .welcome ? .large : .inline)
            .safeAreaInset(edge: .bottom) { navigationButtons }
            .animation(reduceMotion ? nil : .default, value: step)
        }
    }

    private var title: String {
        switch step {
        case .welcome: return "Welcome to Flow"
        case .names: return "About you"
        case .dates: return "Your dates"
        case .details: return "Preferences"
        case .reminders: return "Daily reminder"
        case .summary: return "Check your details"
        }
    }

    /// The pearl grows as setup goes on: early steps show the first
    /// light, later steps the real week from the dates entered.
    private var sceneWeek: Int {
        switch step {
        case .welcome: return 6
        case .names: return 8
        case .dates, .details, .reminders, .summary: return summaryWeek
        }
    }

    private var seaHeader: some View {
        VStack(spacing: 10) {
            SeaSceneView(
                week: sceneWeek,
                lengthCm: PregnancyLogic.weekInfo(forWeeks: sceneWeek).lengthCm,
                progress: Double(step.rawValue + 1) / Double(Step.allCases.count),
                tideTrigger: step.rawValue,
                compact: step != .welcome,
                accessibilityLabelText: "Your inner sea at first light, with "
                    + "\(PregnancyLogic.pearlStage(week: sceneWeek).label). "
                    + "Step \(step.rawValue + 1) of \(Step.allCases.count). "
                    + "Touch the water to make ripples."
            )
            Text("Step \(step.rawValue + 1) of \(Step.allCases.count) · \(PregnancyLogic.pearlStage(week: sceneWeek).label)")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
    }

    // MARK: Steps

    private var welcomeStep: some View {
        List {
            Section {
                seaHeader
                Text("Flow is a calm pregnancy companion. Your baby grows like a pearl in an inner sea — touch the water, follow the tide, week by week.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }

            Section {
                Label("See your baby grow week by week", systemImage: "water.waves")
                Label("Log your day in ten seconds: mood, symptoms, sleep, weight", systemImage: "square.and.pencil")
                Label("Tools: count kicks, time contractions, checklists, food safety", systemImage: "lifepreserver.fill")
            } header: {
                Text("What this app does")
            }

            Section {
                Label("No account, no sign-up", systemImage: "person.crop.circle.badge.checkmark")
                Label("Your data is stored only on this device", systemImage: "lock")
                Label("You can export or delete everything at any time in the More tab", systemImage: "trash")
            } header: {
                Text("Your privacy")
            } footer: {
                DisclaimerFooter()
            }
        }
        .listStyle(.insetGrouped)
        .seaScreenBackground()
    }

    private var namesStep: some View {
        Form {
            Section { seaHeader }
            Section {
                TextField("Your name", text: $name)
                    .textContentType(.givenName)
                    .autocorrectionDisabled()
                    .frame(minHeight: 44)
                TextField("Baby's nickname", text: $babyNickname)
                    .autocorrectionDisabled()
                    .frame(minHeight: 44)
            } header: {
                Text("Names")
            } footer: {
                Text("Both are optional. Your name is only used to greet you, and the nickname is just for you. You can change or remove them later in the More tab.")
            }
        }
        .seaScreenBackground()
    }

    private var datesStep: some View {
        Form {
            Section { seaHeader }
            Section {
                Picker("I know my", selection: $dateBasis) {
                    ForEach(DateBasis.allCases, id: \.self) { basis in
                        Text(basis.rawValue).tag(basis)
                    }
                }
                .pickerStyle(.segmented)
                .frame(minHeight: 44)
                .onChange(of: dateBasis) { _, basis in
                    // Keep both dates describing the same pregnancy.
                    switch basis {
                    case .dueDate:
                        dueDate = PregnancyLogic.dueDate(fromLMP: lmpDate)
                    case .lmp:
                        lmpDate = PregnancyLogic.lmpDate(fromDueDate: dueDate)
                    }
                }

                if dateBasis == .dueDate {
                    DatePicker("Due date", selection: $dueDate, in: dueDateRange, displayedComponents: .date)
                        .frame(minHeight: 44)
                        .onChange(of: dueDate) { _, newValue in
                            lmpDate = PregnancyLogic.lmpDate(fromDueDate: newValue)
                        }
                    LabeledContent("Last period (estimated)",
                                   value: lmpDate.formatted(date: .abbreviated, time: .omitted))
                        .frame(minHeight: 44)
                } else {
                    DatePicker("First day of last period", selection: $lmpDate, in: lmpRange, displayedComponents: .date)
                        .frame(minHeight: 44)
                        .onChange(of: lmpDate) { _, newValue in
                            dueDate = PregnancyLogic.dueDate(fromLMP: newValue)
                        }
                    LabeledContent("Due date (estimated)",
                                   value: dueDate.formatted(date: .abbreviated, time: .omitted))
                        .frame(minHeight: 44)
                }
            } header: {
                Text("Your dates")
            } footer: {
                Text(dateFooter)
            }

            if let validationMessage {
                Section {
                    Label(validationMessage, systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.red)
                        .accessibilityAddTraits(.isStaticText)
                }
            }
        }
        .seaScreenBackground()
    }

    private var detailsStep: some View {
        Form {
            Section { seaHeader }
            Section {
                Toggle("This is my first pregnancy", isOn: $isFirstPregnancy)
                    .frame(minHeight: 44)
                    .tint(SeaPalette.teal)
            } footer: {
                Text("Used only to tailor general information, such as when movements are typically first felt.")
            }

            Section {
                Picker("Units", selection: $units) {
                    ForEach([UnitSystem.metric, UnitSystem.imperial], id: \.self) { unit in
                        Text(unit.label).tag(unit)
                    }
                }
                .pickerStyle(.inline)
            } header: {
                Text("Measurement")
            }
        }
        .seaScreenBackground()
    }

    private var remindersStep: some View {
        Form {
            Section { seaHeader }
            Section {
                Toggle("Daily reminder", isOn: $reminderEnabled)
                    .frame(minHeight: 44)
                    .tint(SeaPalette.teal)
                if reminderEnabled {
                    DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                        .frame(minHeight: 44)
                }
            } header: {
                Text("Daily reminder")
            } footer: {
                Text("A gentle nudge to log your day. You can change or turn this off later in the More tab. iOS may ask for notification permission.")
            }
        }
        .seaScreenBackground()
    }

    private var summaryStep: some View {
        Form {
            Section {
                seaHeader
                Text("You're in the water. From here the tide carries you week by week — and your log starts empty, ready for today.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }

            Section {
                if !trimmedName.isEmpty {
                    LabeledContent("Your name", value: trimmedName)
                        .frame(minHeight: 44)
                }
                if !trimmedNickname.isEmpty {
                    LabeledContent("Baby's nickname", value: trimmedNickname)
                        .frame(minHeight: 44)
                }
                LabeledContent("Due date", value: dueDate.formatted(date: .abbreviated, time: .omitted))
                    .frame(minHeight: 44)
                LabeledContent("Last period (estimated)",
                               value: lmpDate.formatted(date: .abbreviated, time: .omitted))
                    .frame(minHeight: 44)
                LabeledContent("You are about", value: gestationalAgeText)
                    .frame(minHeight: 44)
                LabeledContent("First pregnancy", value: isFirstPregnancy ? "Yes" : "No")
                    .frame(minHeight: 44)
                LabeledContent("Units", value: units.label)
                    .frame(minHeight: 44)
                LabeledContent("Daily reminder",
                               value: reminderEnabled
                                   ? reminderTime.formatted(date: .omitted, time: .shortened)
                                   : "Off")
                    .frame(minHeight: 44)
            } header: {
                Text("Summary")
            } footer: {
                Text("You can change all of this later in the More tab. Your data stays on this device.")
            }
        }
        .seaScreenBackground()
    }

    // MARK: Navigation

    private var navigationButtons: some View {
        HStack(spacing: 12) {
            if step != .welcome {
                Button("Back") { move(by: -1) }
                    .buttonStyle(.bordered)
                    .tint(SeaPalette.teal)
                    .controlSize(.large)
                    .frame(minHeight: 44)
            }

            Button(step == .summary ? "Start using Flow"
                   : step == .welcome ? "Get started" : "Continue") {
                if step == .summary {
                    finish()
                } else {
                    move(by: 1)
                }
            }
            .buttonStyle(SeaPrimaryButtonStyle())
            .frame(maxWidth: .infinity, minHeight: 44)
            .disabled(step == .dates && validationMessage != nil)
            .accessibilityHint(step == .dates && validationMessage != nil
                ? "Fix the date above to continue" : "")
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }

    private func move(by offset: Int) {
        guard let next = Step(rawValue: step.rawValue + offset) else { return }
        step = next
    }

    private func finish() {
        let time = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        let profile = Profile(
            name: trimmedName,
            babyNickname: trimmedNickname,
            dueDate: dueDate,
            lmpDate: lmpDate,
            isFirstPregnancy: isFirstPregnancy,
            units: units,
            appearance: .system,
            reminderEnabled: reminderEnabled,
            reminderHour: time.hour ?? 9,
            reminderMinute: time.minute ?? 0,
            createdAt: Date()
        )
        store.completeOnboarding(profile: profile)
    }

    // MARK: Date validation

    /// A due date can be slightly in the past (overdue) and at most a
    /// full 42-week pregnancy ahead.
    private var dueDateRange: ClosedRange<Date> {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let earliest = calendar.date(byAdding: .day, value: -14, to: today) ?? today
        let latest = calendar.date(byAdding: .day, value: 42 * 7, to: today) ?? today
        return earliest...latest
    }

    /// A last period can be at most 42 weeks ago and not in the future.
    private var lmpRange: ClosedRange<Date> {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let earliest = calendar.date(byAdding: .day, value: -42 * 7, to: today) ?? today
        return earliest...today
    }

    private var validationMessage: String? {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        if dueDate < (calendar.date(byAdding: .day, value: -14, to: today) ?? today) {
            return "That due date is more than two weeks ago. Check the date, or update it after setup if your baby has arrived."
        }
        if dueDate > (calendar.date(byAdding: .day, value: 42 * 7, to: today) ?? today) {
            return "That due date is more than 42 weeks away, which is longer than a pregnancy. Check the date and try again."
        }
        if lmpDate > today {
            return "The first day of your last period can't be in the future."
        }
        return nil
    }

    private var dateFooter: String {
        "Based on these dates, you are about \(gestationalAgeText) along. Due dates are estimates — only about 1 in 20 babies arrive on the exact day. If your care provider has given you a due date from a scan, use that one."
    }

    /// Week shown once dates are set: the real week, with a floor so
    /// the pearl is visible in the earliest weeks.
    private var summaryWeek: Int {
        let age = PregnancyLogic.gestationalAge(dueDate: dueDate, on: Date())
        return max(10, PregnancyLogic.clampedWeek(age.weeks))
    }

    private var gestationalAgeText: String {
        let age = PregnancyLogic.gestationalAge(dueDate: dueDate, on: Date())
        if age.weeks < 0 { return "not yet pregnant by these dates" }
        return "\(age.weeks) weeks, \(age.days) \(age.days == 1 ? "day" : "days")"
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedNickname: String {
        babyNickname.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
