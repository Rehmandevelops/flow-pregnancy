import SwiftUI

// Discover: week guides as forty current markers drifting through three
// seas — the first, second and third trimesters. Scrolling feels like
// sinking deeper (markers fade and tilt as they pass, still under Reduce
// Motion). Tap a marker and that week's detail rises to the top: a
// compact sea scene, baby's size, what's happening, a tip, and the
// checklists. Owns its own NavigationStack; also pushed from Today.
//
// NOTE (Codemagic build #2): the compiler timed out type-checking this
// file when it was one large view with many helper functions returning
// `some View`. Each section is therefore its own small View struct with
// explicit stored properties, and strings are precomputed with explicit
// types, so every expression type-checks independently.

struct DiscoverView: View {
    /// True when pushed from Today: reuse that tab's stack instead of
    /// nesting a second NavigationStack.
    var embedded: Bool = false

    @Environment(PregnancyStore.self) private var store

    /// nil means "follow the current week" until the user picks another.
    @State private var pickedWeek: Int?

    var body: some View {
        if embedded {
            root
        } else {
            NavigationStack { root }
        }
    }

    private var root: some View {
        Group {
            if let profile = store.profile {
                DiscoverContentView(profile: profile, pickedWeek: $pickedWeek)
            } else {
                ScrollView {
                    SeaEmptyStateView(
                        title: "No journey yet",
                        message: "Finish setting up your pregnancy dates and your forty weeks will appear here."
                    )
                    .padding()
                }
                .seaScreenBackground()
            }
        }
        .navigationTitle("Discover")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Content

private struct DiscoverContentView: View {
    let profile: Profile
    @Binding var pickedWeek: Int?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var current: Int {
        let age = PregnancyLogic.gestationalAge(dueDate: profile.dueDate, on: Date())
        return min(40, max(1, age.weeks))
    }

    private var selected: Int {
        min(40, max(1, pickedWeek ?? current))
    }

    var body: some View {
        let currentWeek: Int = current
        let selectedWeek: Int = selected
        let info: WeekInfo = PregnancyLogic.weekInfo(forWeeks: selectedWeek)
        let progress: Double = PregnancyLogic.progressFraction(
            dueDate: profile.dueDate, on: Date()
        )
        let subtitle: String = "Week guides, size guide and timeline — you are at week \(currentWeek). General information only."
        let progressLabel: String = "Pregnancy progress, week \(currentWeek) of 40"

        return ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    SeaBannerView(
                        title: "Discover",
                        subtitle: subtitle,
                        systemImage: "sailboat.fill"
                    )

                    CourseHeaderView(fullness: progress)
                        .accessibilityLabel(progressLabel)

                    DiscoverLinksView()

                    WeekDetailView(
                        profile: profile,
                        info: info,
                        current: currentWeek,
                        selected: selectedWeek
                    )
                    .id("week-detail")

                    WeekPagerView(
                        current: currentWeek,
                        selected: selectedWeek,
                        pickedWeek: $pickedWeek
                    )

                    ForEach(SeaSectionModel.all) { sea in
                        SeaSectionView(
                            profile: profile,
                            sea: sea,
                            current: currentWeek,
                            selected: selectedWeek
                        ) { week in
                            pickedWeek = week
                            if reduceMotion {
                                proxy.scrollTo("week-detail", anchor: .top)
                            } else {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    proxy.scrollTo("week-detail", anchor: .top)
                                }
                            }
                        }
                    }

                    Text("Sizes are averages for general information. Your care provider measures your baby's actual growth at scans.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    DisclaimerFooter()
                }
                .padding()
                .padding(.bottom, 24)
            }
            .seaScreenBackground()
            .toolbar {
                if selectedWeek != currentWeek {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("This week") { pickedWeek = currentWeek }
                            .frame(minHeight: 44)
                    }
                }
            }
        }
    }
}

// MARK: - Discover links (size, timeline, categories, food)

private struct DiscoverLinksView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Guides")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            DiscoverLinkView(
                title: "Size guide",
                detail: "Fruit size, length and weight by week",
                systemImage: "ruler"
            ) { SizeGuideView() }
            DiscoverLinkView(
                title: "Timeline",
                detail: "Milestones from first light to the shore",
                systemImage: "calendar"
            ) { TimelineMilestonesView() }
            DiscoverLinkView(
                title: "Guides by trimester",
                detail: "Week notes and tips, grouped by trimester",
                systemImage: "book.fill"
            ) { TrimesterGuidesView() }
            DiscoverLinkView(
                title: "Food safety",
                detail: "General guidance, searchable",
                systemImage: "fork.knife"
            ) { FoodSafetyView() }
            Text("Week guides below run from week 4 to week 40. General information only — not medical advice for you.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}

private struct DiscoverLinkView<Destination: View>: View {
    let title: String
    let detail: String
    let systemImage: String
    @ViewBuilder let destination: () -> Destination

    var body: some View {
        let label: String = "\(title). \(detail)"
        return NavigationLink {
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
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

// MARK: - Selected week detail

private struct WeekDetailView: View {
    let profile: Profile
    let info: WeekInfo
    let current: Int
    let selected: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            scene
            if selected < 4 {
                Text("Very early days. Week-by-week sizes and notes start at week 4 — for now, rest and book your first appointment when you're ready.")
                    .font(.body)
            } else {
                sizeRow
                happening
                tip
            }
            if selected == current {
                dueDateRow
            }
            checklistsLink
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SeaPalette.foam.opacity(0.55), in: RoundedRectangle(cornerRadius: 20))
    }

    private var header: some View {
        let title: String = selected == current
            ? "Week \(selected) — you are here"
            : "Week \(selected)"
        let trimester: String = trimesterName(week: selected)
        return HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.title2.bold())
                .monospacedDigit()
            Spacer()
            Text(trimester)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var scene: some View {
        let stageLabel: String = PregnancyLogic.pearlStage(week: selected).label
        var label: String = "Week \(selected) in your inner sea, with \(stageLabel)"
        if selected == current {
            label += ". This is your current week."
        } else {
            label += "."
        }
        let sceneProgress: Double = Double(selected) / 40.0
        return SeaSceneView(
            week: selected,
            lengthCm: info.lengthCm,
            progress: sceneProgress,
            tideTrigger: 0,
            compact: true,
            accessibilityLabelText: label
        )
        .frame(maxWidth: .infinity)
    }

    private var sizeRow: some View {
        let title: String = "Baby is about the size of a \(info.fruit)"
        let length: String = PregnancyLogic.lengthString(
            cm: info.lengthCm, units: profile.units
        )
        let weight: String = PregnancyLogic.babyWeightString(
            grams: info.weightGrams, units: profile.units
        )
        let stageLabel: String = PregnancyLogic.pearlStage(week: selected).label
        let detail: String = "\(length) · \(weight) · \(stageLabel)"
        return ShellLabelView(title: title, detail: detail, systemImage: "ruler")
    }

    private var happening: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("What's happening").font(.headline)
            Text(info.note).font(.body)
        }
    }

    private var tip: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tip for this week").font(.subheadline.weight(.semibold))
                Text(info.tip).font(.body)
            }
        } icon: {
            Image(systemName: "sun.horizon.fill")
                .foregroundStyle(SeaPalette.dawnGold)
        }
    }

    private var dueDateRow: some View {
        let value: String = profile.dueDate.formatted(
            date: .abbreviated, time: .omitted
        )
        return LabeledContent("Due date", value: value)
            .frame(minHeight: 44)
    }

    private var checklistsLink: some View {
        NavigationLink {
            ChecklistsView()
        } label: {
            ShellLabelView(
                title: "Checklists",
                detail: "Hospital bag, nursery and to-do lists.",
                systemImage: "checklist"
            )
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Week pager

private struct WeekPagerView: View {
    let current: Int
    let selected: Int
    @Binding var pickedWeek: Int?

    var body: some View {
        let previous: Int = max(1, selected - 1)
        let next: Int = min(40, selected + 1)
        return HStack(spacing: 12) {
            Button {
                pickedWeek = previous
            } label: {
                Label("Week \(previous)", systemImage: "chevron.left")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.bordered)
            .tint(SeaPalette.teal)
            .disabled(selected <= 1)

            Button {
                pickedWeek = next
            } label: {
                Label("Week \(next)", systemImage: "chevron.right")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.bordered)
            .tint(SeaPalette.teal)
            .disabled(selected >= 40)
        }
    }
}

// MARK: - Three seas of current markers

/// One trimester sea: its index and the weeks it covers.
private struct SeaSectionModel: Identifiable {
    let sea: Int
    let firstWeek: Int
    let lastWeek: Int

    var id: Int { sea }
    var weeks: [Int] { Array(firstWeek...lastWeek) }

    static let all: [SeaSectionModel] = [
        SeaSectionModel(sea: 1, firstWeek: 1, lastWeek: 13),
        SeaSectionModel(sea: 2, firstWeek: 14, lastWeek: 27),
        SeaSectionModel(sea: 3, firstWeek: 28, lastWeek: 40)
    ]
}

private func trimesterName(week: Int) -> String {
    switch PregnancyLogic.trimester(weeks: week) {
    case 1: return "First trimester"
    case 2: return "Second trimester"
    default: return "Third trimester"
    }
}

private struct SeaSectionView: View {
    let profile: Profile
    let sea: SeaSectionModel
    let current: Int
    let selected: Int
    let onSelect: (Int) -> Void

    var body: some View {
        let heading: String = "\(trimesterName(week: sea.firstWeek)) · weeks \(sea.firstWeek)–\(sea.lastWeek)"
        return VStack(alignment: .leading, spacing: 10) {
            Text(heading)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)

            ForEach(sea.weeks, id: \.self) { week in
                WeekMarkerRowView(
                    profile: profile,
                    week: week,
                    indexInSea: week - sea.firstWeek,
                    current: current,
                    selected: selected,
                    onSelect: onSelect
                )
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SeaPalette.foam.opacity(0.4), in: RoundedRectangle(cornerRadius: 20))
    }
}

private struct WeekMarkerRowView: View {
    let profile: Profile
    let week: Int
    let indexInSea: Int
    let current: Int
    let selected: Int
    let onSelect: (Int) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let info: WeekInfo = PregnancyLogic.weekInfo(forWeeks: week)
        // The current winds: markers drift left and right as you sink.
        let offsets: [CGFloat] = [0, 40, 64, 40]
        let offset: CGFloat = offsets[indexInSea % offsets.count]
        let isCurrent: Bool = week == current
        let isSelected: Bool = week == selected

        return Button {
            onSelect(week)
        } label: {
            HStack(spacing: 12) {
                Spacer().frame(width: offset)

                CurrentMarkerView(
                    week: week,
                    isCurrent: isCurrent,
                    isSelected: isSelected,
                    sea: PregnancyLogic.seaIndex(week: week)
                )

                markerText(info: info, isCurrent: isCurrent, isSelected: isSelected)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(SeaPalette.teal)
                        .accessibilityHidden(true)
                }
            }
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Depth as markers pass through the viewport; still under
        // Reduce Motion.
        .scrollTransition { content, phase in
            content
                .opacity(reduceMotion || phase.isIdentity ? 1 : 0.55)
                .scaleEffect(reduceMotion ? 1 : CGFloat(1 - abs(phase.value) * 0.06))
                .rotation3DEffect(
                    .degrees(reduceMotion ? 0 : phase.value * -6),
                    axis: (x: 1, y: 0, z: 0)
                )
        }
        .accessibilityLabel(accessibilityLabel(info: info, isCurrent: isCurrent))
        .accessibilityHint("Shows this week's detail")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private func markerText(
        info: WeekInfo, isCurrent: Bool, isSelected: Bool
    ) -> some View {
        let detail: String
        if week < 4 {
            detail = "Very early days"
        } else {
            let length: String = PregnancyLogic.lengthString(
                cm: info.lengthCm, units: profile.units
            )
            detail = "\(info.fruit.capitalized) · \(length)"
        }
        return VStack(alignment: .leading, spacing: 2) {
            Text("Week \(week)")
                .font(.body)
                .fontWeight(isSelected ? .semibold : .regular)
                .monospacedDigit()
                .foregroundStyle(.primary)
            Text(detail)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if isCurrent {
                Text("You are here")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(SeaPalette.teal)
            }
        }
    }

    private func accessibilityLabel(info: WeekInfo, isCurrent: Bool) -> String {
        var label: String = "Week \(week), \(trimesterName(week: week).lowercased())"
        if week >= 4 {
            label += ", \(info.fruit)"
        }
        if isCurrent {
            label += ", current week, you are here"
        }
        return label
    }
}

/// Backwards-compatible name for pushes from Today.
typealias JourneyView = DiscoverView
