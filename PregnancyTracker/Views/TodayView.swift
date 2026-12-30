import SwiftUI

/// Today: the inner sea at first light. The sea scene runs edge to edge
/// at the top — touch it and it ripples — with the week, baby's size and
/// this week's content directly beneath, then a two-tap quick log
/// (tap a mood, tap Save today), water and vitamins, care, and kicks.
/// Saving brings the tide in. Owns its own NavigationStack.
struct TodayView: View {
    @Environment(PregnancyStore.self) private var store

    /// Incremented when a log save succeeds, so the tide comes in.
    @State private var tideTrigger = 0
    /// Mood chosen in the quick log; saved only when Save today is tapped.
    @State private var quickMood: Mood?
    @State private var didLoadMood = false
    @State private var justSaved = false
    /// Zoom transition from the baby-size card into Discover.
    @Namespace private var journeyZoom

    var body: some View {
        NavigationStack {
            Group {
                if let profile = store.profile {
                    content(profile: profile)
                } else {
                    ScrollView {
                        SeaEmptyStateView(
                            title: "Nothing here yet",
                            message: "Finish setting up your pregnancy dates and today will appear here."
                        )
                        .padding()
                    }
                    .seaScreenBackground()
                }
            }
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    dayNightToggle
                }
            }
        }
    }

    private func content(profile: Profile) -> some View {
        let age = PregnancyLogic.gestationalAge(dueDate: profile.dueDate, on: Date())
        let currentWeek = PregnancyLogic.clampedWeek(age.weeks)
        let info = PregnancyLogic.weekInfo(forWeeks: currentWeek)

        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // One hierarchy, no clutter: greeting, baby scene,
                // week and days, quick log, this week's note.
                Text(greeting(name: profile.name))
                    .font(.title3.weight(.semibold))
                    .padding(.horizontal)
                    .padding(.top, 8)

                // The sea in its own reserved zone; no text inside it,
                // so the baby can never sit on words.
                SeaSceneView(
                    week: age.weeks,
                    lengthCm: info.lengthCm,
                    progress: PregnancyLogic.progressFraction(
                        dueDate: profile.dueDate, on: Date()
                    ),
                    tideTrigger: tideTrigger,
                    compact: false,
                    showBaby: true,
                    accessibilityLabelText: seaAccessibilityLabel(
                        profile: profile, weeks: age.weeks, days: age.days, info: info
                    )
                )
                .frame(maxWidth: .infinity)
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: 20) {
                    header(profile: profile, weeks: age.weeks, days: age.days, info: info)
                    quickLog
                    weekContent(info: info, week: currentWeek)
                    todayDetails
                    care
                    DisclaimerFooter()
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
        }
        .seaScreenBackground()
        // Success haptic paired with the tide when a save lands.
        .sensoryFeedback(.success, trigger: tideTrigger)
        .onAppear {
            if !didLoadMood {
                didLoadMood = true
                quickMood = store.todayLog?.mood
            }
        }
    }

    // MARK: Header + this week (above the fold)

    private func header(profile: Profile, weeks: Int, days: Int, info: WeekInfo) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(weeks) weeks, \(days) \(days == 1 ? "day" : "days") pregnant")
                .font(.largeTitle.bold())
                .monospacedDigit()

            ProgressView(value: PregnancyLogic.progressFraction(dueDate: profile.dueDate, on: Date()))
                .tint(SeaPalette.teal)
                .accessibilityLabel("Pregnancy progress")
                .accessibilityValue("\(Int((PregnancyLogic.progressFraction(dueDate: profile.dueDate, on: Date()) * 100).rounded())) percent, \(daysRemainingText(profile: profile))")

            Text("Day \(weeks * 7 + days + 1) · \(trimesterName(week: weeks)) · \(daysRemainingText(profile: profile))")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            NavigationLink {
                JourneyView(embedded: true)
                    .navigationTransition(.zoom(sourceID: "babySize", in: journeyZoom))
            } label: {
                HStack(spacing: 6) {
                    Text("About the size of a \(info.fruit) · \(PregnancyLogic.lengthString(cm: info.lengthCm, units: profile.units)) · \(PregnancyLogic.babyWeightString(grams: info.weightGrams, units: profile.units))")
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .font(.subheadline)
                .matchedTransitionSource(id: "babySize", in: journeyZoom)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .accessibilityElement(children: .contain)
    }

    private func weekContent(info: WeekInfo, week: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("This week")
                .font(.headline)
            Text(info.note).font(.body)
            Text(info.tip)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SeaPalette.foam.opacity(0.55), in: RoundedRectangle(cornerRadius: 20))
    }

    // MARK: Quick log — tap a mood, tap Save today (2 taps)

    private var quickLog: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("How are you today?")
                    .font(.headline)
                Spacer()
                if justSaved || (store.todayLog?.mood != nil && quickMood == store.todayLog?.mood) {
                    Label("Saved", systemImage: "checkmark.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(SeaPalette.teal)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Mood.allCases, id: \.self) { mood in
                        Button {
                            quickMood = mood
                            justSaved = false
                        } label: {
                            Label(mood.label, systemImage: mood.systemImage)
                                .font(.body.weight(quickMood == mood ? .semibold : .regular))
                                .padding(.horizontal, 14)
                                .frame(minHeight: 44)
                                .background(
                                    quickMood == mood ? SeaPalette.teal : SeaPalette.foam.opacity(0.7),
                                    in: Capsule()
                                )
                                .foregroundStyle(quickMood == mood ? SeaPalette.pearl : SeaPalette.ink)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Mood: \(mood.label)")
                        .accessibilityAddTraits(quickMood == mood ? [.isSelected] : [])
                    }
                }
                .padding(.vertical, 2)
            }

            Button {
                saveQuickLog()
            } label: {
                Text("Save today").frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(SeaPrimaryButtonStyle())
            .disabled(quickMood == nil)
            .accessibilityHint(quickMood == nil
                ? "Choose a mood first"
                : "Saves today's mood. Details are optional, in Tools, under Log and weight.")

        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SeaPalette.foam.opacity(0.55), in: RoundedRectangle(cornerRadius: 20))
    }

    private func saveQuickLog() {
        guard let quickMood else { return }
        updateTodayLog { $0.mood = quickMood }
        justSaved = true
        tideTrigger += 1
    }

    // MARK: Water, vitamins, today's summary

    private var todayDetails: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today so far").font(.headline)

            Stepper(value: waterBinding, in: 0...20) {
                Label {
                    HStack {
                        Text("Water for you")
                        Spacer()
                        Text("\(store.todayLog?.waterGlasses ?? 0) \(store.todayLog?.waterGlasses == 1 ? "glass" : "glasses")")
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                } icon: {
                    Image(systemName: "drop.fill").foregroundStyle(SeaPalette.lagoon)
                }
            }
            .frame(minHeight: 44)

            Toggle(isOn: vitaminsBinding) {
                Label("Prenatal vitamins taken", systemImage: "pills")
            }
            .frame(minHeight: 44)
            .tint(SeaPalette.teal)

        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SeaPalette.foam.opacity(0.55), in: RoundedRectangle(cornerRadius: 20))
    }

    private var waterBinding: Binding<Int> {
        Binding(
            get: { store.todayLog?.waterGlasses ?? 0 },
            set: { newValue in
                let previous = store.todayLog?.waterGlasses ?? 0
                updateTodayLog { $0.waterGlasses = newValue }
                // Logging a glass brings the tide in; correcting
                // downwards doesn't celebrate.
                if newValue > previous { tideTrigger += 1 }
            }
        )
    }

    private var vitaminsBinding: Binding<Bool> {
        Binding(
            get: { store.todayLog?.tookVitamins ?? false },
            set: { newValue in
                updateTodayLog { $0.tookVitamins = newValue }
                if newValue { tideTrigger += 1 }
            }
        )
    }

    private func updateTodayLog(_ mutate: (inout DailyLog) -> Void) {
        var log = store.todayLog ?? DailyLog(date: Date())
        mutate(&log)
        store.upsertLog(log)
    }

    // MARK: Care

    private var care: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Care").font(.headline)

            if let appointment = store.nextAppointment {
                VStack(alignment: .leading, spacing: 4) {
                    Label(appointment.title, systemImage: "calendar")
                    Text(appointment.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if !appointment.provider.isEmpty || !appointment.location.isEmpty {
                        Text([appointment.provider, appointment.location]
                            .filter { !$0.isEmpty }
                            .joined(separator: " · "))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .accessibilityElement(children: .combine)
            }

            NavigationLink {
                KickCounterView()
            } label: {
                HStack {
                    Label("Count baby's kicks", systemImage: "timer")
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SeaPalette.foam.opacity(0.55), in: RoundedRectangle(cornerRadius: 20))
    }

    // MARK: Day / night quick toggle

    /// One tap between Day and Night sea; long-press choice (Auto)
    /// lives in More settings. Same single appearance setting.
    private var dayNightToggle: some View {
        let mode = store.profile?.appearance ?? .system
        let isNight = PregnancyLogic.resolvedIsNight(
            mode: mode,
            hour: Calendar.current.component(.hour, from: Date())
        )
        return Button {
            guard var profile = store.profile else { return }
            profile.appearance = isNight ? .light : .dark
            store.updateProfile(profile)
        } label: {
            Label(isNight ? "Day" : "Night",
                  systemImage: isNight ? "sun.max.fill" : "moon.stars.fill")
                .frame(minWidth: 44, minHeight: 44)
        }
        .accessibilityLabel(isNight ? "Switch to day sea" : "Switch to night sea")
        .accessibilityHint("Appearance is set to \(mode.label). Auto, day and night choices are in More settings.")
    }

    // MARK: Words

    private func seaAccessibilityLabel(
        profile: Profile, weeks: Int, days: Int, info: WeekInfo
    ) -> String {
        let nickname = profile.babyNickname
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let subject = nickname.isEmpty ? "Your baby" : nickname
        return "Your inner sea, with \(PregnancyLogic.babyStage(week: weeks).label) growing over \(PregnancyLogic.pearlStage(week: weeks).label). Drag the baby sideways to turn it. "
            + "\(subject) is at week \(weeks) plus \(days) "
            + "\(days == 1 ? "day" : "days"), about the size of a "
            + "\(info.fruit.lowercased()). \(daysRemainingText(profile: profile)). "
            + "Touch the water to make ripples."
    }

    private func trimesterName(week: Int) -> String {
        switch PregnancyLogic.trimester(weeks: week) {
        case 1: return "First trimester"
        case 2: return "Second trimester"
        default: return "Third trimester"
        }
    }

    private func greeting(name: String) -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        let base: String
        switch hour {
        case 5..<12: base = "Good morning"
        case 12..<17: base = "Good afternoon"
        case 17..<22: base = "Good evening"
        default: base = "Hello"
        }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? base : "\(base), \(trimmed)"
    }

    private func daysRemainingText(profile: Profile) -> String {
        let days = PregnancyLogic.daysUntilDue(dueDate: profile.dueDate, on: Date())
        switch days {
        case 0: return "Your due date is today"
        case 1: return "1 day to your due date"
        case 2...: return "\(days) days to your due date"
        case -1: return "1 day past your due date — this is common"
        default: return "\(-days) days past your due date — this is common"
        }
    }
}
