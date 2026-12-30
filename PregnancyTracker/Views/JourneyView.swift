import SwiftUI

/// Discover: week guides as forty current markers drifting through three seas — the
/// first, second and third trimesters. Scrolling feels like sinking
/// deeper (markers fade and tilt as they pass, still under Reduce
/// Motion). Tap a marker and that week's detail rises to the top: a
/// compact sea scene, baby's size, what's happening, a tip, and the
/// checklists. Owns its own NavigationStack; also pushed from Today.
struct DiscoverView: View {
    /// True when pushed from Today: reuse that tab's stack instead of
    /// nesting a second NavigationStack.
    var embedded: Bool = false

    @Environment(PregnancyStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
                content(profile: profile)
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

    private func currentWeek(profile: Profile) -> Int {
        let age = PregnancyLogic.gestationalAge(dueDate: profile.dueDate, on: Date())
        return min(40, max(1, age.weeks))
    }

    private func content(profile: Profile) -> some View {
        let current = currentWeek(profile: profile)
        let selected = min(40, max(1, pickedWeek ?? current))
        let info = PregnancyLogic.weekInfo(forWeeks: selected)
        let progress = PregnancyLogic.progressFraction(dueDate: profile.dueDate, on: Date())

        return ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    SeaBannerView(
                        title: "Discover",
                        subtitle: "Week guides, size guide and timeline — you are at week \(current). General information only.",
                        systemImage: "sailboat.fill"
                    )

                    CourseHeaderView(fullness: progress)
                        .accessibilityLabel("Pregnancy progress, week \(current) of 40")

                    discoverLinks(current: current)

                    weekDetail(profile: profile, info: info, current: current, selected: selected)
                        .id("week-detail")

                    weekPager(current: current, selected: selected)

                    ForEach(Array(seas.enumerated()), id: \.offset) { _, sea in
                        seaSection(
                            profile: profile, sea: sea,
                            current: current, selected: selected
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
                if selected != current {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("This week") { pickedWeek = current }
                            .frame(minHeight: 44)
                    }
                }
            }
        }
    }

    // MARK: Discover links (size, timeline, categories, food)

    private func discoverLinks(current: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Guides")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            discoverLink(title: "Size guide",
                         detail: "Fruit size, length and weight by week",
                         systemImage: "ruler") { SizeGuideView() }
            discoverLink(title: "Timeline",
                         detail: "Milestones from first light to the shore",
                         systemImage: "calendar") { TimelineMilestonesView() }
            discoverLink(title: "Guides by trimester",
                         detail: "Week notes and tips, grouped by trimester",
                         systemImage: "book.fill") { TrimesterGuidesView() }
            discoverLink(title: "Food safety",
                         detail: "General guidance, searchable",
                         systemImage: "fork.knife") { FoodSafetyView() }
            Text("Week guides below run from week 4 to week 40. General information only — not medical advice for you.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private func discoverLink<Destination: View>(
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

    // MARK: Selected week detail

    private func weekDetail(
        profile: Profile, info: WeekInfo, current: Int, selected: Int
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text(selected == current ? "Week \(selected) — you are here" : "Week \(selected)")
                    .font(.title2.bold())
                    .monospacedDigit()
                Spacer()
                Text(trimesterName(week: selected))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            SeaSceneView(
                week: selected,
                lengthCm: info.lengthCm,
                progress: Double(selected) / 40,
                tideTrigger: 0,
                compact: true,
                accessibilityLabelText: "Week \(selected) in your inner sea, with "
                    + "\(PregnancyLogic.pearlStage(week: selected).label)"
                    + (selected == current ? ". This is your current week." : ".")
            )
            .frame(maxWidth: .infinity)

            if selected < 4 {
                Text("Very early days. Week-by-week sizes and notes start at week 4 — for now, rest and book your first appointment when you're ready.")
                    .font(.body)
            } else {
                ShellLabelView(
                    title: "Baby is about the size of a \(info.fruit)",
                    detail: "\(PregnancyLogic.lengthString(cm: info.lengthCm, units: profile.units)) · \(PregnancyLogic.babyWeightString(grams: info.weightGrams, units: profile.units)) · \(PregnancyLogic.pearlStage(week: selected).label)",
                    systemImage: "ruler"
                )

                VStack(alignment: .leading, spacing: 4) {
                    Text("What's happening").font(.headline)
                    Text(info.note).font(.body)
                }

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

            if selected == current {
                LabeledContent("Due date",
                               value: profile.dueDate.formatted(date: .abbreviated, time: .omitted))
                    .frame(minHeight: 44)
            }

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
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SeaPalette.foam.opacity(0.55), in: RoundedRectangle(cornerRadius: 20))
    }

    private func weekPager(current: Int, selected: Int) -> some View {
        HStack(spacing: 12) {
            Button {
                pickedWeek = max(1, selected - 1)
            } label: {
                Label("Week \(max(1, selected - 1))", systemImage: "chevron.left")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.bordered)
            .tint(SeaPalette.teal)
            .disabled(selected <= 1)

            Button {
                pickedWeek = min(40, selected + 1)
            } label: {
                Label("Week \(min(40, selected + 1))", systemImage: "chevron.right")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.bordered)
            .tint(SeaPalette.teal)
            .disabled(selected >= 40)
        }
    }

    // MARK: Three seas of current markers

    /// (sea index, weeks) — the three trimesters, weeks 1–40.
    private var seas: [(sea: Int, weeks: ClosedRange<Int>)] {
        [(1, 1...13), (2, 14...27), (3, 28...40)]
    }

    private func trimesterName(week: Int) -> String {
        switch PregnancyLogic.trimester(weeks: week) {
        case 1: return "First trimester"
        case 2: return "Second trimester"
        default: return "Third trimester"
        }
    }

    private func seaSection(
        profile: Profile,
        sea: (sea: Int, weeks: ClosedRange<Int>),
        current: Int,
        selected: Int,
        onSelect: @escaping (Int) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("\(trimesterName(week: sea.weeks.lowerBound)) · weeks \(sea.weeks.lowerBound)–\(sea.weeks.upperBound)")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)

            ForEach(Array(sea.weeks), id: \.self) { week in
                markerRow(
                    profile: profile, week: week,
                    indexInSea: week - sea.weeks.lowerBound,
                    current: current, selected: selected,
                    onSelect: onSelect
                )
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SeaPalette.foam.opacity(0.4), in: RoundedRectangle(cornerRadius: 20))
    }

    private func markerRow(
        profile: Profile,
        week: Int,
        indexInSea: Int,
        current: Int,
        selected: Int,
        onSelect: @escaping (Int) -> Void
    ) -> some View {
        let info = PregnancyLogic.weekInfo(forWeeks: week)
        // The current winds: markers drift left and right as you sink.
        let offsets: [CGFloat] = [0, 40, 64, 40]
        let offset = offsets[indexInSea % offsets.count]

        return Button {
            onSelect(week)
        } label: {
            HStack(spacing: 12) {
                Spacer().frame(width: offset)

                CurrentMarkerView(
                    week: week,
                    isCurrent: week == current,
                    isSelected: week == selected,
                    sea: PregnancyLogic.seaIndex(week: week)
                )

                VStack(alignment: .leading, spacing: 2) {
                    Text("Week \(week)")
                        .font(.body)
                        .fontWeight(week == selected ? .semibold : .regular)
                        .monospacedDigit()
                        .foregroundStyle(.primary)
                    Text(week < 4
                        ? "Very early days"
                        : "\(info.fruit.capitalized) · "
                            + PregnancyLogic.lengthString(cm: info.lengthCm, units: profile.units))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if week == current {
                        Text("You are here")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(SeaPalette.teal)
                    }
                }

                Spacer()

                if week == selected {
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
        .accessibilityLabel("Week \(week), \(trimesterName(week: week).lowercased())"
            + (week < 4 ? "" : ", \(info.fruit)")
            + (week == current ? ", current week, you are here" : ""))
        .accessibilityHint("Shows this week's detail")
        .accessibilityAddTraits(week == selected ? [.isSelected] : [])
    }
}

/// Backwards-compatible name for pushes from Today.
typealias JourneyView = DiscoverView
