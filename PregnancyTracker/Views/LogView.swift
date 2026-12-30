// LogView.swift — Log: quick daily log first, details when you want
// them, plus calendar, trends and history. Saving brings the tide in
// on the compact sea scene above (tideTrigger), with a success haptic.
//
// Quick log is the main action: tap a mood, tap Save today — ten
// seconds. Everything else (symptoms, energy, sleep, water, weight,
// blood pressure, vitamins, journal) sits under "Add details".
// Editing is explicit: changes stay in a draft until Save.

import Charts
import SwiftUI

struct LogView: View {
    /// True when pushed from Tools: reuse that tab's stack.
    var embedded: Bool = false

    @Environment(PregnancyStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var draft = DailyLog(date: Date())
    @State private var baseline = DailyLog(date: Date())
    @State private var didLoad = false
    @State private var editingLog: DailyLog?
    @State private var showDetails = false
    @State private var justSaved = false
    /// Incremented on each successful save: drives the success haptic
    /// and, as the scene's tideTrigger, the tide reward.
    @State private var saveCount = 0
    /// Last deleted log, kept briefly so Undo can restore it.
    @State private var deletedLog: DailyLog?
    @State private var calendarMonth = Calendar.current.date(
        from: Calendar.current.dateComponents([.year, .month], from: Date())
    ) ?? Date()

    /// Views render after onboarding; the fallback only satisfies the type.
    private var profile: Profile { store.profile ?? Profile(dueDate: Date()) }

    private var isDirty: Bool { draft != baseline }

    private var currentWeek: Int {
        PregnancyLogic.clampedWeek(
            PregnancyLogic.gestationalAge(dueDate: profile.dueDate, on: Date()).weeks
        )
    }
    private var currentLengthCm: Double {
        PregnancyLogic.weekInfo(forWeeks: currentWeek).lengthCm
    }
    private var seaProgress: Double {
        PregnancyLogic.progressFraction(dueDate: profile.dueDate, on: Date())
    }

    private var pastLogs: [DailyLog] {
        store.data.logs
            .filter { !Calendar.current.isDateInToday($0.date) }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        if embedded {
            root
        } else {
            NavigationStack { root }
        }
    }

    private var root: some View {
        Group {
            List {
                Section {
                    SeaBannerView(
                        title: "Log your day",
                        subtitle: "A mood and one tap is enough — details are optional",
                        systemImage: "square.and.pencil"
                    )
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))

                    SeaSceneView(
                        week: currentWeek,
                        lengthCm: currentLengthCm,
                        progress: seaProgress,
                        tideTrigger: saveCount,
                        compact: true,
                        accessibilityLabelText: "Your inner sea at week \(currentWeek). Saving today's log brings the tide in. Touch the water to make ripples."
                    )
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                }

                quickLogSection
                detailsSection
                calendarSection
                trendsSection
                historySection

                Section {
                    DisclaimerFooter()
                }
            }
            .listStyle(.insetGrouped)
            .seaScreenBackground()
            .sensoryFeedback(.success, trigger: saveCount)
            .navigationTitle("Log and weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveToday() }
                        .disabled(!isDirty)
                }
            }
            .safeAreaInset(edge: .bottom) {
                if let deletedLog {
                    undoBanner(deletedLog)
                }
            }
            .onAppear(perform: loadTodayIfNeeded)
            .sheet(item: $editingLog) { log in
                EditLogSheet(log: log, units: profile.units) { saved in
                    store.upsertLog(saved)
                    saveCount += 1
                    if Calendar.current.isDateInToday(saved.date) {
                        draft = saved
                        baseline = saved
                    }
                }
            }
        }
    }

    // MARK: - Quick log (first, ten seconds)

    private var quickLogSection: some View {
        Section {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Mood.allCases, id: \.self) { mood in
                        Button {
                            draft.mood = mood
                            justSaved = false
                        } label: {
                            Label(mood.label, systemImage: mood.systemImage)
                                .font(.body.weight(draft.mood == mood ? .semibold : .regular))
                                .padding(.horizontal, 14)
                                .frame(minHeight: 44)
                                .background(
                                    draft.mood == mood ? SeaPalette.teal : SeaPalette.foam.opacity(0.7),
                                    in: Capsule()
                                )
                                .foregroundStyle(draft.mood == mood ? SeaPalette.pearl : SeaPalette.ink)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Mood: \(mood.label)")
                        .accessibilityAddTraits(draft.mood == mood ? [.isSelected] : [])
                    }
                }
                .padding(.vertical, 2)
            }
            .listRowSeparator(.hidden)

            Button {
                saveToday()
            } label: {
                Text("Save today").frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(SeaPrimaryButtonStyle())
            .disabled(draft.mood == nil && !isDirty)
            .listRowSeparator(.hidden)

            if justSaved && !isDirty {
                Label("Saved — tide's in. See you tomorrow.", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(SeaPalette.teal)
                    .accessibilityAddTraits(.isStaticText)
            }
        } header: {
            Text("Quick log — how are you today?")
        } footer: {
            Text("Tap a mood, tap Save today. That's a complete log; everything below is optional.")
        }
    }

    // MARK: - Add details (progressive disclosure)

    private var detailsSection: some View {
        Section {
            DisclosureGroup(isExpanded: $showDetails) {
                DailyLogDetailRows(log: $draft, units: profile.units)
            } label: {
                Label("Add details", systemImage: "slider.horizontal.3")
                    .frame(minHeight: 44)
            }
            .tint(SeaPalette.teal)
        } footer: {
            Text("Symptoms, energy, sleep, water, weight, blood pressure, vitamins and journal — only if you want them. Notes for you and your provider, not a score.")
        }
    }

    // MARK: - Calendar

    private var calendarSection: some View {
        Section {
            HStack {
                Button {
                    moveMonth(by: -1)
                } label: {
                    Image(systemName: "chevron.left").frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel("Previous month")
                Spacer()
                Text(calendarMonth.formatted(.dateTime.month(.wide).year()))
                    .font(.headline)
                Spacer()
                Button {
                    moveMonth(by: 1)
                } label: {
                    Image(systemName: "chevron.right").frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel("Next month")
                .disabled(isCurrentMonth)
            }
            .buttonStyle(.borderless)
            .tint(SeaPalette.teal)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 4) {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
                ForEach(Array(calendarDays.enumerated()), id: \.offset) { _, day in
                    if let day {
                        calendarDay(day)
                    } else {
                        Color.clear.frame(minHeight: 44)
                    }
                }
            }
        } header: {
            Text("Calendar")
        } footer: {
            Text("A filled drop means you logged that day. Tap a day to view or edit it.")
        }
    }

    private var isCurrentMonth: Bool {
        Calendar.current.isDate(calendarMonth, equalTo: Date(), toGranularity: .month)
    }

    private var weekdaySymbols: [String] {
        let symbols = Calendar.current.veryShortWeekdaySymbols
        let first = Calendar.current.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    /// Days of the shown month, padded with nils to align the first day.
    private var calendarDays: [Date?] {
        let calendar = Calendar.current
        guard let range = calendar.range(of: .day, in: .month, for: calendarMonth),
              let firstDay = calendar.date(
                from: calendar.dateComponents([.year, .month], from: calendarMonth)
              ) else { return [] }
        let leading = (calendar.component(.weekday, from: firstDay)
            - calendar.firstWeekday + 7) % 7
        let days: [Date?] = range.compactMap {
            calendar.date(byAdding: .day, value: $0 - 1, to: firstDay)
        }
        return Array(repeating: nil, count: leading) + days
    }

    private func calendarDay(_ day: Date) -> some View {
        let calendar = Calendar.current
        let log = store.log(for: day)
        let isToday = calendar.isDateInToday(day)
        let isFuture = calendar.startOfDay(for: day) > calendar.startOfDay(for: Date())

        return Button {
            editingLog = log ?? DailyLog(date: day)
        } label: {
            VStack(spacing: 2) {
                Text("\(calendar.component(.day, from: day))")
                    .font(.body)
                    .fontWeight(isToday ? .bold : .regular)
                    .monospacedDigit()
                Image(systemName: log == nil ? "drop" : "drop.fill")
                    .font(.caption2)
                    .foregroundStyle(log == nil ? Color.secondary.opacity(0.4) : SeaPalette.lagoon)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(
                isToday ? SeaPalette.teal.opacity(0.15) : Color.clear,
                in: RoundedRectangle(cornerRadius: 10)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isFuture)
        .opacity(isFuture ? 0.35 : 1)
        .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).month().day())
            + (isToday ? ", today" : "")
            + (log == nil ? ", no log" : ", logged"))
        .accessibilityHint(isFuture ? "" : "Opens this day's log")
    }

    private func moveMonth(by offset: Int) {
        if let next = Calendar.current.date(byAdding: .month, value: offset, to: calendarMonth) {
            calendarMonth = next
        }
    }

    // MARK: - Trends

    @ViewBuilder
    private var trendsSection: some View {
        Section("Trends") {
            if store.weightLogs.count >= 2 {
                Chart(store.weightLogs, id: \.date) { entry in
                    LineMark(
                        x: .value("Date", entry.date),
                        y: .value("Weight", displayWeight(kg: entry.kg))
                    )
                    .foregroundStyle(SeaPalette.teal)
                    PointMark(
                        x: .value("Date", entry.date),
                        y: .value("Weight", displayWeight(kg: entry.kg))
                    )
                    .foregroundStyle(SeaPalette.lagoon)
                }
                .chartYAxisLabel(profile.units == .metric ? "kg" : "lb")
                .frame(minHeight: 180)
                .accessibilityLabel("Weight over time chart")
            } else {
                SeaEmptyStateView(
                    title: "No weight trend yet",
                    message: "Add your weight under Add details on two different days and a chart will appear here."
                )
            }

            if let sleep = averageSleep {
                LabeledContent("Average sleep (logged days)",
                               value: String(format: "%.1f hours", sleep))
                    .frame(minHeight: 44)
            }
            if let water = averageWater {
                LabeledContent("Average water (logged days)",
                               value: String(format: "%.1f glasses", water))
                    .frame(minHeight: 44)
            }
        }
    }

    private var averageSleep: Double? {
        let values = store.data.logs.compactMap(\.sleepHours)
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }

    private var averageWater: Double? {
        let values = store.data.logs.map(\.waterGlasses).filter { $0 > 0 }
        guard !values.isEmpty else { return nil }
        return Double(values.reduce(0, +)) / Double(values.count)
    }

    // MARK: - History

    @ViewBuilder
    private var historySection: some View {
        Section("History") {
            if pastLogs.isEmpty {
                SeaEmptyStateView(
                    title: "No past logs yet",
                    message: "Days you log will be kept here. Tap one to edit that day, or swipe to delete it — you can undo a delete."
                )
            } else {
                ForEach(pastLogs) { log in
                    Button {
                        editingLog = log
                    } label: {
                        LogHistoryRow(log: log, units: profile.units)
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            delete(log)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .contextMenu {
                        Button {
                            editingLog = log
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        Button(role: .destructive) {
                            delete(log)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }

    private func undoBanner(_ log: DailyLog) -> some View {
        HStack(spacing: 12) {
            Text("Log deleted")
                .font(.subheadline.weight(.semibold))
            Spacer()
            Button("Undo") {
                store.upsertLog(log)
                deletedLog = nil
            }
            .font(.body.weight(.semibold))
            .frame(minHeight: 44)
            Button {
                deletedLog = nil
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel("Dismiss")
        }
        .padding(.horizontal)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
        .padding(.bottom, 8)
        .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
    }

    // MARK: - Actions

    private func loadTodayIfNeeded() {
        guard !didLoad else { return }
        didLoad = true
        let today = store.todayLog ?? DailyLog(date: Date())
        draft = today
        baseline = today
    }

    private func saveToday() {
        store.upsertLog(draft)
        baseline = draft
        justSaved = true
        saveCount += 1
    }

    private func delete(_ log: DailyLog) {
        store.deleteLog(id: log.id)
        withAnimation(reduceMotion ? nil : .default) {
            deletedLog = log
        }
        // The undo offer fades after a few seconds; the delete itself
        // is already saved, and Undo restores the exact entry.
        Task {
            try? await Task.sleep(for: .seconds(6))
            if deletedLog?.id == log.id {
                withAnimation(reduceMotion ? nil : .default) {
                    deletedLog = nil
                }
            }
        }
    }

    private func displayWeight(kg: Double) -> Double {
        profile.units == .metric ? kg : kg * 2.204_622_621_8
    }
}

// MARK: - History row

private struct LogHistoryRow: View {
    let log: DailyLog
    let units: UnitSystem

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(log.date, format: .dateTime.weekday(.wide).month().day())
                .font(.body)
                .foregroundStyle(.primary)
            if !summary.isEmpty {
                Text(summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var summary: String {
        var parts: [String] = []
        if let mood = log.mood { parts.append(mood.label) }
        if !log.symptoms.isEmpty {
            parts.append(log.symptoms.map(\.label).joined(separator: ", "))
        }
        if let kg = log.weightKg {
            parts.append(PregnancyLogic.weightString(kg: kg, units: units))
        }
        if log.waterGlasses > 0 { parts.append("\(log.waterGlasses) glasses of water") }
        if !log.journal.isEmpty { parts.append("Journal entry") }
        return parts.joined(separator: " · ")
    }
}

// MARK: - Edit sheet (any day)

private struct EditLogSheet: View {
    @Environment(\.dismiss) private var dismiss

    let units: UnitSystem
    let onSave: (DailyLog) -> Void

    @State private var draft: DailyLog

    init(log: DailyLog, units: UnitSystem, onSave: @escaping (DailyLog) -> Void) {
        self.units = units
        self.onSave = onSave
        _draft = State(initialValue: log)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SeaBannerView(
                        title: Calendar.current.isDateInToday(draft.date)
                            ? "Today's log" : "That day's log",
                        subtitle: "Mood first — details only if you want them",
                        systemImage: "square.and.pencil"
                    )
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                }
                Section("Mood") {
                    Picker("Mood", selection: $draft.mood) {
                        Text("Not set").tag(Mood?.none)
                        ForEach(Mood.allCases, id: \.self) { mood in
                            Label(mood.label, systemImage: mood.systemImage)
                                .tag(Mood?.some(mood))
                        }
                    }
                    .frame(minHeight: 44)
                }
                Section("Details") {
                    DailyLogDetailRows(log: $draft, units: units)
                }
            }
            .seaScreenBackground()
            .navigationTitle(draft.date.formatted(.dateTime.month().day().year()))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        onSave(draft)
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Detail rows (shared by Add details + edit sheet)

/// Rows only — embed in a `List`/`Form` inside a `NavigationStack`
/// (the symptoms picker pushes). Mood lives in the quick log / edit
/// sheet, so it is not repeated here.
struct DailyLogDetailRows: View {
    @Binding var log: DailyLog
    let units: UnitSystem

    @State private var weightText: String
    @State private var systolicText: String
    @State private var diastolicText: String

    init(log: Binding<DailyLog>, units: UnitSystem) {
        _log = log
        self.units = units
        let value = log.wrappedValue
        _weightText = State(initialValue: value.weightKg.map {
            Self.format(units == .metric ? $0 : $0 * 2.204_622_621_8)
        } ?? "")
        _systolicText = State(initialValue: value.systolic.map(String.init) ?? "")
        _diastolicText = State(initialValue: value.diastolic.map(String.init) ?? "")
    }

    var body: some View {
        NavigationLink {
            SymptomPickerView(selection: $log.symptoms)
        } label: {
            LabeledContent("Symptoms", value: symptomsSummary)
        }
        .frame(minHeight: 44)

        Picker("Energy", selection: $log.energy) {
            Text("Not set").tag(Int?.none)
            ForEach(1...5, id: \.self) { level in
                Text("\(level)").tag(Int?.some(level))
            }
        }
        .pickerStyle(.segmented)
        .frame(minHeight: 44)

        Stepper(value: sleepBinding, in: 0...16, step: 0.5) {
            LabeledContent("Sleep", value: sleepSummary)
        }
        .frame(minHeight: 44)

        Stepper(value: $log.waterGlasses, in: 0...30) {
            LabeledContent("Water", value: "\(log.waterGlasses) glasses")
        }
        .frame(minHeight: 44)

        Toggle("Took vitamins", isOn: $log.tookVitamins)
            .frame(minHeight: 44)
            .tint(SeaPalette.teal)

        LabeledContent(units == .metric ? "Weight (kg)" : "Weight (lb)") {
            TextField("Optional", text: $weightText)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .onChange(of: weightText) { _, newValue in
                    if let entered = Double(newValue.replacingOccurrences(of: ",", with: ".")),
                       entered > 0 {
                        log.weightKg = units == .metric ? entered : entered / 2.204_622_621_8
                    } else {
                        log.weightKg = nil
                    }
                }
        }
        .frame(minHeight: 44)

        LabeledContent("Systolic") {
            TextField("Optional", text: $systolicText)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .onChange(of: systolicText) { _, newValue in
                    log.systolic = Int(newValue)
                }
        }
        .frame(minHeight: 44)

        LabeledContent("Diastolic") {
            TextField("Optional", text: $diastolicText)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .onChange(of: diastolicText) { _, newValue in
                    log.diastolic = Int(newValue)
                }
        }
        .frame(minHeight: 44)

        VStack(alignment: .leading, spacing: 4) {
            Text("Blood pressure is for your records only — talk to your provider about readings. Flow does not interpret them.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text("Journal")
                .font(.subheadline.weight(.semibold))
            TextEditor(text: $log.journal)
                .frame(minHeight: 100)
                .accessibilityLabel("Journal")
        }
    }

    private var symptomsSummary: String {
        log.symptoms.isEmpty
            ? "None"
            : log.symptoms.map(\.label).joined(separator: ", ")
    }

    private var sleepBinding: Binding<Double> {
        Binding(
            get: { log.sleepHours ?? 8 },
            set: { log.sleepHours = $0 }
        )
    }

    private var sleepSummary: String {
        guard let sleepHours = log.sleepHours else { return "Not set" }
        let hours = Int(sleepHours)
        let minutes = Int((sleepHours - Double(hours)) * 60)
        return minutes == 0 ? "\(hours) hr" : "\(hours) hr \(minutes) min"
    }

    private static func format(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1)))
    }
}

// MARK: - Symptoms picker

private struct SymptomPickerView: View {
    @Binding var selection: [Symptom]

    var body: some View {
        List(Symptom.allCases, id: \.self) { symptom in
            Button {
                toggle(symptom)
            } label: {
                HStack {
                    Text(symptom.label)
                        .foregroundStyle(.primary)
                    Spacer()
                    if selection.contains(symptom) {
                        Image(systemName: "checkmark")
                            .foregroundStyle(SeaPalette.teal)
                            .accessibilityHidden(true)
                    }
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(selection.contains(symptom) ? .isSelected : [])
        }
        .seaScreenBackground()
        .navigationTitle("Symptoms")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func toggle(_ symptom: Symptom) {
        if let index = selection.firstIndex(of: symptom) {
            selection.remove(at: index)
        } else {
            selection.append(symptom)
        }
    }
}
