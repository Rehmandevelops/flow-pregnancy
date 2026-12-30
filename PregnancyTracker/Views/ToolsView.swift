// ToolsView.swift — Flow tools, inside the inner sea.
//
// Every tool is an object in the water — shells and pearls under a sea
// banner — with plain names a tired person can find in three seconds:
// Kick counter, Log and weight, Contraction timer, Checklists
// (hospital bag included), Baby names, Birth plan, Appointments
// (home: Community), Due date calculator. Food safety lives in
// Discover; questions for my provider live in Community. No riddle
// labels: the sea carries the feeling, the words carry the job.
//
// Native iOS (HIG, Operate mode): system controls, Dynamic Type, SF
// Symbols, 44pt+ targets, Reduce Motion and VoiceOver throughout. Stats
// are descriptive only; nothing here interprets a pattern or sets a
// threshold. Medical safety copy is unchanged from the previous design.

import SwiftUI

struct ToolsView: View {
    @Environment(PregnancyStore.self) private var store

    private var week: Int {
        guard let profile = store.profile else { return 20 }
        return PregnancyLogic.clampedWeek(
            PregnancyLogic.gestationalAge(dueDate: profile.dueDate, on: Date()).weeks
        )
    }

    private var progress: Double {
        guard let profile = store.profile else { return 0.5 }
        return PregnancyLogic.progressFraction(dueDate: profile.dueDate, on: Date())
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    SeaBannerView(
                        title: "Tools",
                        subtitle: "Counting, timing, planning, and checking — all in one calm place",
                        systemImage: "water.waves"
                    )

                    SeaSceneView(
                        week: week,
                        lengthCm: PregnancyLogic.weekInfo(forWeeks: week).lengthCm,
                        progress: progress,
                        tideTrigger: 0,
                        compact: true,
                        accessibilityLabelText: "The inner sea at week \(week). Your tools rest in the water below as shells and pearls."
                    )

                    toolGroup(title: "Tracking") {
                        toolLink(
                            title: "Kick counter",
                            detail: "Tap the open water for each kick",
                            systemImage: "hand.tap.fill"
                        ) { KickCounterView() }
                        toolLink(
                            title: "Log and weight",
                            detail: "Daily log, weight trend, calendar and history",
                            systemImage: "square.and.pencil"
                        ) { LogView(embedded: true) }
                        toolLink(
                            title: "Contraction timer",
                            detail: "Time each wave as it comes and goes",
                            systemImage: "timer"
                        ) { ContractionTimerView() }
                    }

                    toolGroup(title: "Planning") {
                        toolLink(
                            title: "Checklists",
                            detail: "Hospital bag, nursery and to-do shells to gather",
                            systemImage: "checklist"
                        ) { ChecklistsView() }
                        toolLink(
                            title: "Baby names",
                            detail: "Names kept as pearls — star your favourites",
                            systemImage: "sparkles"
                        ) { BabyNamesView() }
                        toolLink(
                            title: "Birth plan",
                            detail: "Chart your course toward the shore",
                            systemImage: "map.fill"
                        ) { BirthPlanView() }
                        toolLink(
                            title: "Appointments",
                            detail: "Calendar and reminders — kept in Community",
                            systemImage: "calendar"
                        ) { AppointmentsView() }
                        toolLink(
                            title: "Due date calculator",
                            detail: "From first light to the shore",
                            systemImage: "calendar.badge.clock"
                        ) { DueDateCalculatorView() }
                    }


                    DisclaimerFooter()
                        .padding(.horizontal, 4)
                }
                .padding(16)
            }
            .seaScreenBackground()
            .navigationTitle("Tools")
        }
    }

    @ViewBuilder
    private func toolGroup<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(SeaPalette.ink)
                .textCase(.uppercase)
                .tracking(0.6)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func toolLink<Destination: View>(
        title: String,
        detail: String,
        systemImage: String,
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
            .background(
                SeaPalette.foam.opacity(0.72),
                in: RoundedRectangle(cornerRadius: 20, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(SeaPalette.lagoon.opacity(0.45), lineWidth: 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title). \(detail)")
    }
}

// MARK: - Shared formatting

private func durationText(seconds: Double) -> String {
    let total = max(0, Int(seconds.rounded()))
    let hours = total / 3600
    let minutes = (total % 3600) / 60
    let secs = total % 60
    if hours > 0 { return "\(hours) hr \(minutes) min" }
    if minutes > 0 { return "\(minutes) min \(secs) sec" }
    return "\(secs) sec"
}

private func clockText(seconds: Double) -> String {
    let total = max(0, Int(seconds))
    return String(format: "%d:%02d", total / 60, total % 60)
}

/// Success / status line used after saves, with an optional undo action.
/// Announced as one element so VoiceOver reads the outcome, not fragments.
private struct StatusBannerView: View {
    let message: String
    var systemImage: String = "checkmark.circle.fill"
    var undoTitle: String? = nil
    var onUndo: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .foregroundStyle(SeaPalette.teal)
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
            SeaPalette.lagoon.opacity(0.22),
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Kick counter

struct KickCounterView: View {
    @Environment(PregnancyStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var startedAt: Date?
    @State private var kickTimes: [Date] = []
    @State private var showingDiscardConfirmation = false
    @State private var savedSessionCount = 0
    /// Incremented per kick (water tap or button) for haptic + pearl pulse.
    @State private var kickTapCount = 0
    @State private var statusMessage: String?
    @State private var lastDeletedSession: KickSession?

    private var history: [KickSession] {
        store.data.kickSessions.sorted { $0.startedAt > $1.startedAt }
    }

    var body: some View {
        List {
            Section {
                SeaBannerView(
                    title: "Kick counter",
                    subtitle: "Tap the open water each time you feel a kick",
                    systemImage: "hand.tap.fill"
                )
                .seaRow()

                ZStack {
                    OpenWaterView(
                        accessibilityLabelText: startedAt == nil
                            ? "Open water. Double tap to start counting kicks."
                            : "Open water. \(kickTimes.count) kicks counted. Double tap to record a kick."
                    ) { _ in
                        recordKickOrStart()
                    }

                    // The pearl pulses once per kick; with Reduce Motion it
                    // simply appears at rest size instead of scaling.
                    Circle()
                        .fill(SeaPalette.pearl)
                        .frame(width: 34, height: 34)
                        .overlay(Circle().stroke(SeaPalette.dawnGold, lineWidth: 2))
                        .scaleEffect(reduceMotion ? 1 : (kickTapCount == 0 ? 1 : 1.18))
                        .animation(
                            reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.55),
                            value: kickTapCount
                        )
                        .accessibilityHidden(true)
                        .allowsHitTesting(false)
                }
                .seaRow()

                TimelineView(.periodic(from: .now, by: 1)) { context in
                    VStack(spacing: 8) {
                        Text("\(kickTimes.count)")
                            .font(.system(.largeTitle, design: .rounded).weight(.bold))
                            .monospacedDigit()
                            .foregroundStyle(SeaPalette.ink)
                            .contentTransition(.numericText())
                            .animation(
                                reduceMotion ? nil : .spring(response: 0.4, dampingFraction: 0.8),
                                value: kickTimes.count
                            )
                            .accessibilityLabel("\(kickTimes.count) kicks counted")
                        Text(startedAt.map { clockText(seconds: context.date.timeIntervalSince($0)) } ?? "0:00")
                            .font(.title3)
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
            } header: {
                Text("Session")
            } footer: {
                Text("Tap the water each time you feel a kick; ripples spread from where your finger lands. Many providers suggest getting to know your baby's usual pattern of movement. Ask yours what they recommend for you, and contact them promptly if movement feels different from usual.")
            }

            if let statusMessage {
                Section {
                    StatusBannerView(
                        message: statusMessage,
                        undoTitle: lastDeletedSession == nil ? nil : "Undo"
                    ) {
                        if let session = lastDeletedSession {
                            store.addKickSession(session)
                            lastDeletedSession = nil
                            self.statusMessage = "Session restored."
                        }
                    }
                    .seaRow()
                }
            }

            Section {
                if startedAt == nil {
                    Button {
                        startedAt = Date()
                        kickTimes = []
                        statusMessage = nil
                    } label: {
                        Label("Start counting", systemImage: "play.fill")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(SeaPrimaryButtonStyle())
                } else {
                    Button {
                        recordKickOrStart()
                    } label: {
                        Label("Record kick", systemImage: "plus.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 56)
                    }
                    .buttonStyle(SeaPrimaryButtonStyle())

                    Button {
                        _ = kickTimes.popLast()
                    } label: {
                        Label("Undo last kick", systemImage: "arrow.uturn.backward")
                            .frame(minHeight: 44)
                    }
                    .disabled(kickTimes.isEmpty)

                    Button {
                        finishSession()
                    } label: {
                        Label("Finish and save", systemImage: "checkmark.circle")
                            .frame(minHeight: 44)
                    }
                    .disabled(kickTimes.isEmpty)

                    Button(role: .destructive) {
                        showingDiscardConfirmation = true
                    } label: {
                        Label("Discard session", systemImage: "trash")
                            .frame(minHeight: 44)
                    }
                }
            }

            Section("History") {
                if history.isEmpty {
                    SeaEmptyStateView(
                        title: "The water is still",
                        message: "No kick sessions yet. Saved sessions will appear here with their count and duration. Tap the water above to start counting."
                    )
                    .seaRow()
                } else {
                    ForEach(history) { session in
                        KickSessionRow(session: session)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    lastDeletedSession = session
                                    store.deleteKickSession(id: session.id)
                                    statusMessage = "Session deleted."
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .seaScreenBackground()
        .sensoryFeedback(.success, trigger: savedSessionCount)
        .sensoryFeedback(.impact(weight: .light), trigger: kickTapCount)
        .navigationTitle("Kick counter")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Discard this session?",
            isPresented: $showingDiscardConfirmation,
            titleVisibility: .visible
        ) {
            Button("Discard", role: .destructive) { reset() }
            Button("Keep counting", role: .cancel) {}
        }
    }

    /// Water tap (or Record kick): first tap starts the session, every
    /// tap after that records a kick with a light haptic and pearl pulse.
    private func recordKickOrStart() {
        if startedAt == nil {
            startedAt = Date()
            kickTimes = []
            statusMessage = nil
        } else {
            kickTimes.append(Date())
            kickTapCount += 1
        }
    }

    private func finishSession() {
        guard let startedAt else { return }
        store.addKickSession(
            KickSession(id: UUID(), startedAt: startedAt, endedAt: Date(), kickTimes: kickTimes)
        )
        savedSessionCount += 1
        statusMessage = "Saved \(kickTimes.count) kicks to History."
        lastDeletedSession = nil
        reset()
    }

    private func reset() {
        startedAt = nil
        kickTimes = []
    }
}

private struct KickSessionRow: View {
    let session: KickSession

    var body: some View {
        let stats = PregnancyLogic.kickStats(session: session)
        VStack(alignment: .leading, spacing: 4) {
            Text(session.startedAt, format: .dateTime.month().day().hour().minute())
                .font(.body)
            Text(summary(stats: stats))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private func summary(
        stats: (count: Int, durationSeconds: Double, kicksPerHour: Double?, timeToTenthSeconds: Double?)
    ) -> String {
        var parts = [
            "\(stats.count) kicks",
            durationText(seconds: stats.durationSeconds)
        ]
        if let perHour = stats.kicksPerHour {
            parts.append("\(perHour.formatted(.number.precision(.fractionLength(0...1)))) per hour")
        }
        if let tenth = stats.timeToTenthSeconds {
            parts.append("10th kick at \(durationText(seconds: tenth))")
        }
        return parts.joined(separator: " · ")
    }
}

// MARK: - Contraction timer

struct ContractionTimerView: View {
    @Environment(PregnancyStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var sessionStartedAt: Date?
    @State private var contractions: [Contraction] = []
    @State private var currentStart: Date?
    @State private var showingClearConfirmation = false
    @State private var waveTrigger = 0
    @State private var savedSessionCount = 0
    @State private var statusMessage: String?
    @State private var lastDeletedSession: ContractionSession?

    private var history: [ContractionSession] {
        store.data.contractionSessions.sorted { $0.startedAt > $1.startedAt }
    }

    var body: some View {
        List {
            Section {
                SeaBannerView(
                    title: "Contraction timer",
                    subtitle: "Waves in, waves out — time each one as it passes",
                    systemImage: "water.waves"
                )
                .seaRow()

                // The tide itself: layered waves that roll while a
                // contraction is being timed and rest still between them.
                TideWavesView(isRolling: currentStart != nil, reduceMotion: reduceMotion)
                    .frame(height: 92)
                    .accessibilityLabel(
                        currentStart == nil
                            ? "Calm waves. No contraction in progress."
                            : "Rolling waves. A contraction is being timed."
                    )
                    .seaRow()
            }

            Section {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    VStack(spacing: 8) {
                        Text(currentStart.map { clockText(seconds: context.date.timeIntervalSince($0)) } ?? "0:00")
                            .font(.largeTitle.weight(.semibold))
                            .monospacedDigit()
                            .foregroundStyle(SeaPalette.ink)
                        Text(currentStart == nil ? "No contraction in progress" : "Contraction in progress")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
            } header: {
                Text("Timer")
            } footer: {
                Text("Like watching the tide: each wave timed as it comes and goes. This timer only records timing. Contact your provider or place of birth for guidance on when to come in — ask them ahead of time what they recommend for you.")
            }

            if let statusMessage {
                Section {
                    StatusBannerView(
                        message: statusMessage,
                        undoTitle: lastDeletedSession == nil ? nil : "Undo"
                    ) {
                        if let session = lastDeletedSession {
                            store.addContractionSession(session)
                            lastDeletedSession = nil
                            self.statusMessage = "Session restored."
                        }
                    }
                    .seaRow()
                }
            }

            Section {
                if currentStart == nil {
                    Button {
                        let now = Date()
                        if sessionStartedAt == nil { sessionStartedAt = now }
                        currentStart = now
                        waveTrigger += 1
                        statusMessage = nil
                    } label: {
                        Label("Start contraction", systemImage: "play.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 56)
                    }
                    .buttonStyle(SeaPrimaryButtonStyle())
                } else {
                    Button {
                        if let start = currentStart {
                            contractions.append(
                                Contraction(id: UUID(), startedAt: start, endedAt: Date())
                            )
                        }
                        currentStart = nil
                        waveTrigger += 1
                    } label: {
                        Label("End contraction", systemImage: "stop.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 56)
                    }
                    .buttonStyle(SeaPrimaryButtonStyle())
                }

                Button {
                    _ = contractions.popLast()
                } label: {
                    Label("Undo last contraction", systemImage: "arrow.uturn.backward")
                        .frame(minHeight: 44)
                }
                .disabled(contractions.isEmpty || currentStart != nil)

                Button {
                    saveSession()
                } label: {
                    Label("Save session", systemImage: "checkmark.circle")
                        .frame(minHeight: 44)
                }
                .disabled(contractions.isEmpty || currentStart != nil)

                Button(role: .destructive) {
                    showingClearConfirmation = true
                } label: {
                    Label("Clear", systemImage: "trash")
                        .frame(minHeight: 44)
                }
                .disabled(contractions.isEmpty && currentStart == nil)
            }

            if !contractions.isEmpty {
                Section("This session") {
                    ForEach(Array(contractions.enumerated().reversed()), id: \.element.id) { index, contraction in
                        LabeledContent {
                            Text(rowDetail(index: index, contraction: contraction))
                                .foregroundStyle(.secondary)
                        } label: {
                            Label(
                                contraction.startedAt.formatted(.dateTime.hour().minute().second()),
                                systemImage: "water.waves"
                            )
                        }
                    }
                }
            }

            Section("History") {
                if history.isEmpty {
                    SeaEmptyStateView(
                        title: "No tides recorded yet",
                        message: "No saved sessions. Time contractions above, then save the session to keep it here."
                    )
                    .seaRow()
                } else {
                    ForEach(history) { session in
                        ContractionSessionRow(session: session)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    lastDeletedSession = session
                                    store.deleteContractionSession(id: session.id)
                                    statusMessage = "Session deleted."
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .seaScreenBackground()
        .sensoryFeedback(.impact(weight: .medium), trigger: waveTrigger)
        .sensoryFeedback(.success, trigger: savedSessionCount)
        .navigationTitle("Contraction timer")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Clear this session?",
            isPresented: $showingClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("Clear", role: .destructive) { reset() }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func rowDetail(index: Int, contraction: Contraction) -> String {
        var parts: [String] = []
        if let endedAt = contraction.endedAt {
            parts.append(durationText(seconds: endedAt.timeIntervalSince(contraction.startedAt)))
        }
        if index > 0 {
            // Start-to-start, matching PregnancyLogic.contractionStats.
            let apart = contraction.startedAt.timeIntervalSince(contractions[index - 1].startedAt)
            parts.append("\(durationText(seconds: apart)) apart")
        }
        return parts.joined(separator: " · ")
    }

    private func saveSession() {
        guard let sessionStartedAt, !contractions.isEmpty else { return }
        store.addContractionSession(
            ContractionSession(id: UUID(), startedAt: sessionStartedAt, contractions: contractions)
        )
        savedSessionCount += 1
        statusMessage = "Saved \(contractions.count) contractions to History."
        lastDeletedSession = nil
        reset()
    }

    private func reset() {
        sessionStartedAt = nil
        contractions = []
        currentStart = nil
    }
}

/// Layered tide waves drawn in code. Rolling while timing, still at rest,
/// and always still with Reduce Motion (the timer text carries the state).
private struct TideWavesView: View {
    let isRolling: Bool
    let reduceMotion: Bool

    var body: some View {
        if isRolling && !reduceMotion {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                waves(phase: context.date.timeIntervalSinceReferenceDate)
            }
        } else {
            waves(phase: 0)
        }
    }

    private func waves(phase: Double) -> some View {
        Canvas { canvas, size in
            let layers: [(color: Color, base: CGFloat, amplitude: CGFloat, speed: Double)] = [
                (SeaPalette.lagoon.opacity(0.45), 0.42, 7, 0.9),
                (SeaPalette.teal.opacity(0.55), 0.58, 9, 0.65),
                (SeaPalette.deepTeal.opacity(0.8), 0.74, 11, 0.45)
            ]
            for layer in layers {
                var path = Path()
                path.move(to: CGPoint(x: 0, y: size.height))
                let steps = 48
                for step in 0...steps {
                    let x = size.width * CGFloat(step) / CGFloat(steps)
                    let angle = Double(step) / Double(steps) * .pi * 4
                        + phase * layer.speed * 2
                    let y = size.height * layer.base
                        + CGFloat(sin(angle)) * layer.amplitude
                    path.addLine(to: CGPoint(x: x, y: y))
                }
                path.addLine(to: CGPoint(x: size.width, y: size.height))
                path.closeSubpath()
                canvas.fill(path, with: .color(layer.color))
            }
            // Foam line riding the front wave.
            var foam = Path()
            let steps = 48
            for step in 0...steps {
                let x = size.width * CGFloat(step) / CGFloat(steps)
                let angle = Double(step) / Double(steps) * .pi * 4 + phase * 0.9
                let y = size.height * 0.74 + CGFloat(sin(angle)) * 11
                if step == 0 {
                    foam.move(to: CGPoint(x: x, y: y))
                } else {
                    foam.addLine(to: CGPoint(x: x, y: y))
                }
            }
            canvas.stroke(foam, with: .color(SeaPalette.foam), lineWidth: 2)
        }
        .background(
            SeaPalette.pearl.opacity(0.35),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

private struct ContractionSessionRow: View {
    let session: ContractionSession

    var body: some View {
        let stats = PregnancyLogic.contractionStats(session: session)
        VStack(alignment: .leading, spacing: 4) {
            Text(session.startedAt, format: .dateTime.month().day().hour().minute())
                .font(.body)
            Text(summary(stats: stats))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private func summary(
        stats: (count: Int, averageDurationSeconds: Double?, averageGapSeconds: Double?)
    ) -> String {
        var parts = ["\(stats.count) contractions"]
        if let duration = stats.averageDurationSeconds {
            parts.append("avg \(durationText(seconds: duration))")
        }
        if let gap = stats.averageGapSeconds {
            parts.append("avg gap \(durationText(seconds: gap))")
        }
        return parts.joined(separator: " · ")
    }
}

// MARK: - Due date calculator

struct DueDateCalculatorView: View {
    @Environment(PregnancyStore.self) private var store

    @State private var lmpDate = Date()
    @State private var didLoad = false
    @State private var showingSavedConfirmation = false
    @State private var previousProfile: Profile?
    @State private var statusMessage: String?

    private var profile: Profile { store.profile ?? Profile(dueDate: Date()) }

    private var dueDate: Date { PregnancyLogic.dueDate(fromLMP: lmpDate) }

    private var week: Int {
        PregnancyLogic.clampedWeek(
            PregnancyLogic.gestationalAge(dueDate: dueDate, on: Date()).weeks
        )
    }

    var body: some View {
        Form {
            Section {
                SeaBannerView(
                    title: "Due date calculator",
                    subtitle: "First light to the shore — work out your due date from your last period",
                    systemImage: "sunrise.fill"
                )
                .seaRow()

                SeaSceneView(
                    week: week,
                    lengthCm: PregnancyLogic.weekInfo(forWeeks: week).lengthCm,
                    progress: PregnancyLogic.progressFraction(dueDate: dueDate, on: Date()),
                    tideTrigger: week,
                    compact: true,
                    accessibilityLabelText: "First light over the inner sea, week \(week) of the way to the shore."
                )
                .seaRow()
            }

            Section {
                DatePicker(
                    "First day of last period",
                    selection: $lmpDate,
                    in: ...Date(),
                    displayedComponents: .date
                )
            } header: {
                Text("First day of last period")
            } footer: {
                Text("Estimated by adding 280 days from the first day of your last period. Your provider may date your pregnancy differently, for example from an ultrasound.")
            }

            Section("Estimate") {
                LabeledContent("Due date") {
                    Text(dueDate, format: .dateTime.weekday(.wide).month().day().year())
                }
                LabeledContent("Today", value: currentAgeText)
                LabeledContent(
                    "Trimester",
                    value: "\(PregnancyLogic.trimester(weeks: PregnancyLogic.gestationalAge(dueDate: dueDate, on: Date()).weeks))"
                )
            }

            if let statusMessage {
                Section {
                    StatusBannerView(
                        message: statusMessage,
                        undoTitle: previousProfile == nil ? nil : "Undo"
                    ) {
                        if let previousProfile {
                            store.updateProfile(previousProfile)
                            self.previousProfile = nil
                            self.statusMessage = "Due date restored."
                        }
                    }
                    .seaRow()
                }
            }

            Section {
                Button("Use as my due date") {
                    previousProfile = profile
                    var updated = profile
                    updated.dueDate = dueDate
                    updated.lmpDate = lmpDate
                    store.updateProfile(updated)
                    statusMessage = "Due date updated."
                    showingSavedConfirmation = true
                }
                .frame(minHeight: 44)
            }
        }
        .seaScreenBackground()
        .navigationTitle("Due date calculator")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard !didLoad else { return }
            didLoad = true
            if let lmp = profile.lmpDate {
                lmpDate = lmp
            } else if let estimated = Calendar.current.date(
                byAdding: .day, value: -280, to: profile.dueDate
            ) {
                lmpDate = estimated
            }
        }
        .alert("Due date updated", isPresented: $showingSavedConfirmation) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your profile now uses \(dueDate.formatted(.dateTime.month().day().year())). You can undo this on this screen.")
        }
    }

    private var currentAgeText: String {
        let age = PregnancyLogic.gestationalAge(dueDate: dueDate, on: Date())
        return "\(age.weeks) weeks, \(age.days) days"
    }
}

// MARK: - Checklists

struct ChecklistsView: View {
    @Environment(PregnancyStore.self) private var store

    @State private var kind: ChecklistKind = .hospitalBag
    @State private var showingAddSheet = false
    @State private var toggleCount = 0
    @State private var statusMessage: String?
    @State private var lastDeletedItem: ChecklistItem?

    private var items: [ChecklistItem] {
        store.data.checklistItems
            .filter { $0.kind == kind }
            .sorted { $0.sortOrder < $1.sortOrder }
    }

    var body: some View {
        List {
            Section {
                SeaBannerView(
                    title: "Checklists",
                    subtitle: "Shells to gather before the big day",
                    systemImage: "checklist"
                )
                .seaRow()
            }

            Section {
                Picker("Checklist", selection: $kind) {
                    ForEach(ChecklistKind.allCases, id: \.self) { kind in
                        Text(kind.label).tag(kind)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .accessibilityLabel("Checklist")

                if !items.isEmpty {
                    LabeledContent("Gathered", value: "\(items.filter(\.isDone).count) of \(items.count)")
                    ProgressView(
                        value: Double(items.filter(\.isDone).count),
                        total: Double(items.count)
                    )
                    .tint(SeaPalette.teal)
                    .accessibilityLabel("Checklist progress")
                    .accessibilityValue("\(items.filter(\.isDone).count) of \(items.count) done")
                }
            }

            if let statusMessage {
                Section {
                    StatusBannerView(
                        message: statusMessage,
                        undoTitle: lastDeletedItem == nil ? nil : "Undo"
                    ) {
                        if let item = lastDeletedItem {
                            store.addChecklistItem(kind: item.kind, title: item.title)
                            if item.isDone,
                               let restored = store.data.checklistItems
                                   .filter({ $0.kind == item.kind && $0.title == item.title && !$0.isDone })
                                   .max(by: { $0.sortOrder < $1.sortOrder }) {
                                store.toggleChecklistItem(id: restored.id)
                            }
                            lastDeletedItem = nil
                            self.statusMessage = "Item restored."
                        }
                    }
                    .seaRow()
                }
            }

            Section {
                if items.isEmpty {
                    SeaEmptyStateView(
                        title: "No shells gathered yet",
                        message: "Tap + to add your first \(kind.label.lowercased()) item, and tick shells off as you gather them."
                    )
                    .seaRow()
                } else {
                    ForEach(items) { item in
                        Button {
                            store.toggleChecklistItem(id: item.id)
                            toggleCount += 1
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(item.isDone ? SeaPalette.teal : .secondary)
                                    .accessibilityHidden(true)
                                ShellLabelView(
                                    title: item.title,
                                    detail: item.isDone
                                        ? "\(kind.label) · gathered"
                                        : "\(kind.label) · still to gather",
                                    systemImage: kind.systemImage
                                )
                                .strikethrough(item.isDone)
                                .opacity(item.isDone ? 0.6 : 1)
                            }
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(item.title)
                        .accessibilityValue(item.isDone ? "Done" : "Not done")
                        .accessibilityHint("Double tap to \(item.isDone ? "mark not done" : "mark done")")
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                lastDeletedItem = item
                                store.deleteChecklistItem(id: item.id)
                                statusMessage = "Deleted \"\(item.title)\"."
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .seaScreenBackground()
        .sensoryFeedback(.selection, trigger: toggleCount)
        .navigationTitle("Checklists")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingAddSheet = true
                } label: {
                    Label("Add item", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddTextSheet(title: "Add item", prompt: "Item") { text in
                store.addChecklistItem(kind: kind, title: text)
                statusMessage = "Added \"\(text)\" to \(kind.label)."
                lastDeletedItem = nil
            }
        }
    }
}

// MARK: - Baby names

struct BabyNamesView: View {
    @Environment(PregnancyStore.self) private var store

    @State private var showingAddSheet = false
    @State private var favouriteCount = 0
    @State private var statusMessage: String?
    @State private var lastDeletedName: BabyName?

    private var names: [BabyName] {
        store.data.babyNames.sorted {
            if $0.isFavorite != $1.isFavorite { return $0.isFavorite }
            return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }

    var body: some View {
        List {
            Section {
                SeaBannerView(
                    title: "Baby names",
                    subtitle: "Names kept as pearls — star favourites to keep them on top",
                    systemImage: "sparkles"
                )
                .seaRow()
            }

            if let statusMessage {
                Section {
                    StatusBannerView(
                        message: statusMessage,
                        undoTitle: lastDeletedName == nil ? nil : "Undo"
                    ) {
                        if let deleted = lastDeletedName {
                            store.addBabyName(name: deleted.name, note: deleted.note)
                            if deleted.isFavorite,
                               let restored = store.data.babyNames
                                   .first(where: { $0.name == deleted.name && !$0.isFavorite }) {
                                store.toggleFavoriteName(id: restored.id)
                            }
                            lastDeletedName = nil
                            self.statusMessage = "\"\(deleted.name)\" restored."
                        }
                    }
                    .seaRow()
                }
            }

            if names.isEmpty {
                Section {
                    SeaEmptyStateView(
                        title: "No pearls yet",
                        message: "Tap + to add a name you're considering. Star your favorites to keep them at the top."
                    )
                    .seaRow()
                }
            } else {
                ForEach(names) { babyName in
                    HStack {
                        PearlNameView(
                            name: babyName.name,
                            detail: babyName.note.isEmpty
                                ? "A name kept as a pearl"
                                : babyName.note,
                            isFavourite: babyName.isFavorite
                        )
                        Spacer()
                        Button {
                            store.toggleFavoriteName(id: babyName.id)
                            favouriteCount += 1
                        } label: {
                            Image(systemName: babyName.isFavorite ? "star.fill" : "star")
                                .foregroundStyle(babyName.isFavorite ? SeaPalette.dawnGold : .secondary)
                                .frame(minWidth: 44, minHeight: 44)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(
                            babyName.isFavorite
                                ? "Remove \(babyName.name) from favorites"
                                : "Mark \(babyName.name) as favorite"
                        )
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            lastDeletedName = babyName
                            store.deleteBabyName(id: babyName.id)
                            statusMessage = "Deleted \"\(babyName.name)\"."
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .seaScreenBackground()
        .sensoryFeedback(.selection, trigger: favouriteCount)
        .navigationTitle("Baby names")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingAddSheet = true
                } label: {
                    Label("Add name", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddBabyNameSheet { name, note in
                store.addBabyName(name: name, note: note)
                statusMessage = "Added \"\(name)\"."
                lastDeletedName = nil
            }
        }
    }
}

private struct AddBabyNameSheet: View {
    @Environment(\.dismiss) private var dismiss

    let onAdd: (String, String) -> Void

    @State private var name = ""
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SeaBannerView(
                        title: "Add name",
                        subtitle: "A new pearl for the collection",
                        systemImage: "sparkles"
                    )
                    .seaRow()
                }
                TextField("Name", text: $name)
                    .textInputAutocapitalization(.words)
                TextField("Note (optional)", text: $note)
            }
            .seaScreenBackground()
            .navigationTitle("Add name")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        onAdd(
                            name.trimmingCharacters(in: .whitespacesAndNewlines),
                            note.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Birth plan

struct BirthPlanView: View {
    @Environment(PregnancyStore.self) private var store

    @State private var supportPerson = ""
    @State private var birthPlace = ""
    @State private var painRelief = ""
    @State private var environment = ""
    @State private var feedingPlan = ""
    @State private var otherWishes = ""
    @State private var didLoad = false
    @State private var savedCount = 0
    @State private var statusMessage: String?

    private var draftPlan: BirthPlan {
        var plan = store.data.birthPlan
        plan.supportPerson = supportPerson
        plan.birthPlace = birthPlace
        plan.painRelief = painRelief
        plan.environment = environment
        plan.feedingPlan = feedingPlan
        plan.otherWishes = otherWishes
        return plan
    }

    private var isDirty: Bool { draftPlan != store.data.birthPlan }

    /// How much of the course to shore is charted: filled choices of six.
    private var filledCount: Int {
        [supportPerson, birthPlace, painRelief, environment, feedingPlan, otherWishes]
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .count
    }
    private var courseFullness: Double { Double(filledCount) / 6.0 }

    var body: some View {
        Form {
            Section {
                VStack(spacing: 6) {
                    CourseHeaderView(fullness: courseFullness)
                    Text("Charting your course to shore")
                        .font(.headline)
                        .foregroundStyle(SeaPalette.ink)
                    Text("\(filledCount) of 6 choices charted. Each preference you add marks more of the way.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .seaRow()
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Birth plan course chart. \(filledCount) of 6 choices charted.")
            }

            if draftPlan.isEmpty {
                Section {
                    SeaEmptyStateView(
                        title: "No course charted yet",
                        message: "No birth plan yet. Write down your preferences below, save, then share the summary with your provider or support person."
                    )
                    .seaRow()
                }
            }

            if let statusMessage {
                Section {
                    StatusBannerView(message: statusMessage)
                        .seaRow()
                }
            }

            Section("People and place") {
                TextField("Support person", text: $supportPerson, axis: .vertical)
                TextField("Where you plan to give birth", text: $birthPlace, axis: .vertical)
            }

            Section("During labor") {
                TextField("Pain relief preferences", text: $painRelief, axis: .vertical)
                TextField("Environment (lighting, music, visitors)", text: $environment, axis: .vertical)
            }

            Section("After birth") {
                TextField("Feeding plan", text: $feedingPlan, axis: .vertical)
                TextField("Anything else", text: $otherWishes, axis: .vertical)
            }

            Section {
                ShareLink(item: draftPlan.summaryText) {
                    Label("Share summary", systemImage: "square.and.arrow.up")
                        .frame(minHeight: 44)
                }
                .disabled(draftPlan.isEmpty)

                if isDirty {
                    Button {
                        loadFromStore()
                        statusMessage = "Changes discarded."
                    } label: {
                        Label("Discard changes", systemImage: "arrow.uturn.backward")
                            .frame(minHeight: 44)
                    }
                }
            } footer: {
                Text("A birth plan is a starting point for discussion. Plans can change, and your care team will talk through options with you.")
            }
        }
        .seaScreenBackground()
        .sensoryFeedback(.success, trigger: savedCount)
        .navigationTitle("Birth plan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    store.updateBirthPlan(draftPlan)
                    savedCount += 1
                    statusMessage = "Birth plan saved."
                }
                .disabled(!isDirty)
            }
        }
        .onAppear {
            guard !didLoad else { return }
            didLoad = true
            loadFromStore()
        }
    }

    private func loadFromStore() {
        let plan = store.data.birthPlan
        supportPerson = plan.supportPerson
        birthPlace = plan.birthPlace
        painRelief = plan.painRelief
        environment = plan.environment
        feedingPlan = plan.feedingPlan
        otherWishes = plan.otherWishes
    }
}

// MARK: - Food safety

struct FoodSafetyView: View {
    @State private var searchText = ""

    private var results: [FoodItem] { FoodSafety.search(searchText) }

    var body: some View {
        List {
            Section {
                SeaBannerView(
                    title: "Food safety",
                    subtitle: "The shore shelf — general information, searchable",
                    systemImage: "fork.knife"
                )
                .seaRow()
            }

            Section {
                if results.isEmpty {
                    SeaEmptyStateView(
                        title: "Nothing on this shelf",
                        message: searchText.isEmpty
                            ? "Search the shelf for a food to see general guidance."
                            : "No foods match \"\(searchText)\". Try a shorter search."
                    )
                    .seaRow()
                } else {
                    ForEach(results, id: \.name) { item in
                        NavigationLink {
                            FoodSafetyDetailView(item: item)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.name)
                                    .font(.body)
                                GuidanceLabel(guidance: item.guidance)
                            }
                            .frame(minHeight: 44)
                        }
                    }
                }
            } header: {
                Text("On the shore shelf — general information")
            } footer: {
                Text("General information only, not medical advice. Guidance varies by country and by person — check with your provider, especially if you're unsure about a food.")
            }
        }
        .listStyle(.insetGrouped)
        .seaScreenBackground()
        .navigationTitle("Food safety")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $searchText, prompt: "Search foods")
    }
}

private struct GuidanceLabel: View {
    let guidance: FoodItem.Guidance

    var body: some View {
        Label(guidance.label, systemImage: systemImage)
            .font(.subheadline)
            .foregroundStyle(color)
    }

    private var systemImage: String { guidance.systemImage }

    private var color: Color {
        switch guidance {
        case .commonlyConsideredSafe: return SeaPalette.teal
        case .useCaution: return SeaPalette.dawnGold
        case .generallyAvoid: return .red
        }
    }
}

private struct FoodSafetyDetailView: View {
    let item: FoodItem

    var body: some View {
        List {
            Section {
                SeaBannerView(
                    title: item.name,
                    subtitle: "From the shore shelf — general information",
                    systemImage: "fork.knife"
                )
                .seaRow()
            }
            Section("Guidance") {
                GuidanceLabel(guidance: item.guidance)
            }
            Section("Details") {
                Text(item.detail)
            }
            Section {
                DisclaimerFooter()
            }
        }
        .listStyle(.insetGrouped)
        .seaScreenBackground()
        .navigationTitle(item.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Doctor questions

struct DoctorQuestionsView: View {
    @Environment(PregnancyStore.self) private var store

    @State private var showingAddSheet = false
    @State private var toggleCount = 0
    @State private var statusMessage: String?
    @State private var lastDeletedQuestion: DoctorQuestion?

    private var questions: [DoctorQuestion] {
        store.data.doctorQuestions.sorted {
            if $0.isAsked != $1.isAsked { return !$0.isAsked }
            return $0.createdAt < $1.createdAt
        }
    }

    var body: some View {
        List {
            Section {
                SeaBannerView(
                    title: "Questions for my provider",
                    subtitle: "Notes to bring to your next visit",
                    systemImage: "questionmark.bubble.fill"
                )
                .seaRow()
            }

            if let statusMessage {
                Section {
                    StatusBannerView(
                        message: statusMessage,
                        undoTitle: lastDeletedQuestion == nil ? nil : "Undo"
                    ) {
                        if let deleted = lastDeletedQuestion {
                            store.addDoctorQuestion(text: deleted.text)
                            if deleted.isAsked,
                               let restored = store.data.doctorQuestions
                                   .first(where: { $0.text == deleted.text && !$0.isAsked }) {
                                store.toggleDoctorQuestion(id: restored.id)
                            }
                            lastDeletedQuestion = nil
                            self.statusMessage = "Question restored."
                        }
                    }
                    .seaRow()
                }
            }

            if questions.isEmpty {
                Section {
                    SeaEmptyStateView(
                        title: "No questions noted yet",
                        message: "Tap + to note a question as it comes to mind, then check it off at your appointment."
                    )
                    .seaRow()
                }
            } else {
                ForEach(questions) { question in
                    Button {
                        store.toggleDoctorQuestion(id: question.id)
                        toggleCount += 1
                    } label: {
                        HStack {
                            Image(systemName: question.isAsked ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(question.isAsked ? SeaPalette.teal : .secondary)
                                .accessibilityHidden(true)
                            Text(question.text)
                                .foregroundStyle(.primary)
                                .strikethrough(question.isAsked)
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(question.text)
                    .accessibilityValue(question.isAsked ? "Asked" : "Not asked yet")
                    .accessibilityHint("Double tap to \(question.isAsked ? "mark not asked" : "mark asked")")
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            lastDeletedQuestion = question
                            store.deleteDoctorQuestion(id: question.id)
                            statusMessage = "Question deleted."
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .seaScreenBackground()
        .sensoryFeedback(.selection, trigger: toggleCount)
        .navigationTitle("Questions for my provider")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingAddSheet = true
                } label: {
                    Label("Add question", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddTextSheet(title: "Add question", prompt: "Question") { text in
                store.addDoctorQuestion(text: text)
                statusMessage = "Question added."
                lastDeletedQuestion = nil
            }
        }
    }
}

// MARK: - Shared add sheet

private struct AddTextSheet: View {
    @Environment(\.dismiss) private var dismiss

    let title: String
    let prompt: String
    let onAdd: (String) -> Void

    @State private var text = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SeaBannerView(
                        title: title,
                        subtitle: "Kept on this device, in Flow",
                        systemImage: "plus.circle.fill"
                    )
                    .seaRow()
                }
                TextField(prompt, text: $text, axis: .vertical)
            }
            .seaScreenBackground()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        onAdd(text.trimmingCharacters(in: .whitespacesAndNewlines))
                        dismiss()
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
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
