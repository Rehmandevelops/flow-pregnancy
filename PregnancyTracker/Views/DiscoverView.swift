// DiscoverView.swift — Discover sub-screens: Size guide, Timeline
// milestones, and Guides by trimester. All content comes from the
// existing week table (WeekData) — general information only, labelled
// as such, never invented medical articles. Food safety also lives in
// Discover (FoodSafetyView, in ToolsView.swift).

import SwiftUI

// MARK: - Size guide

/// Week strip (4–40) with fruit size and length/weight stat cards,
/// in the inner sea. Sizes are averages for general information.
struct SizeGuideView: View {
    @Environment(PregnancyStore.self) private var store
    @State private var pickedWeek: Int?

    private var profile: Profile { store.profile ?? Profile(dueDate: Date()) }

    private var currentWeek: Int {
        PregnancyLogic.clampedWeek(
            PregnancyLogic.gestationalAge(dueDate: profile.dueDate, on: Date()).weeks
        )
    }

    private var selectedWeek: Int { pickedWeek ?? currentWeek }
    private var info: WeekInfo { PregnancyLogic.weekInfo(forWeeks: selectedWeek) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Week \(selectedWeek) · about the size of a \(info.fruit)")
                    .font(.title3.weight(.semibold))
                    .monospacedDigit()

                SeaSceneView(
                    week: selectedWeek,
                    lengthCm: info.lengthCm,
                    progress: Double(selectedWeek) / 40,
                    tideTrigger: 0,
                    compact: true,
                    showBaby: true,
                    accessibilityLabelText: "Week \(selectedWeek) in your inner sea, with \(PregnancyLogic.babyStage(week: selectedWeek).label), about the size of a \(info.fruit.lowercased()), \(PregnancyLogic.lengthString(cm: info.lengthCm, units: profile.units)) long. Drag the baby sideways to turn it."
                )

                weekStrip

                HStack(spacing: 12) {
                    statCard(title: "Length",
                             value: PregnancyLogic.lengthString(cm: info.lengthCm, units: profile.units),
                             systemImage: "ruler")
                    statCard(title: "Weight",
                             value: PregnancyLogic.babyWeightString(grams: info.weightGrams, units: profile.units),
                             systemImage: "scalemass.fill")
                }

                Text(info.note)
                    .font(.body)

                Text("Sizes are averages for general information. Your care provider measures your baby's actual growth at scans.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                DisclaimerFooter()
            }
            .padding()
            .padding(.bottom, 24)
        }
        .seaScreenBackground()
        .navigationTitle("Size guide")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var weekStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(4...40, id: \.self) { week in
                    Button {
                        pickedWeek = week
                    } label: {
                        VStack(spacing: 2) {
                            Text("\(week)")
                                .font(.body.weight(week == selectedWeek ? .bold : .regular))
                                .monospacedDigit()
                            if week == currentWeek {
                                Text("now")
                                    .font(.caption2.weight(.semibold))
                            }
                        }
                        .frame(minWidth: 44, minHeight: 44)
                        .padding(.horizontal, 4)
                        .background(
                            week == selectedWeek ? SeaPalette.teal : SeaPalette.foam.opacity(0.7),
                            in: RoundedRectangle(cornerRadius: 14)
                        )
                        .foregroundStyle(week == selectedWeek ? SeaPalette.pearl : SeaPalette.ink)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Week \(week)\(week == currentWeek ? ", current week" : "")")
                    .accessibilityAddTraits(week == selectedWeek ? [.isSelected] : [])
                }
            }
            .padding(.vertical, 2)
        }
        .accessibilityLabel("Choose a week, 4 to 40")
    }

    private func statCard(title: String, value: String, systemImage: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(SeaPalette.teal)
            Text(value)
                .font(.title3.bold())
                .monospacedDigit()
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .background(SeaPalette.foam.opacity(0.55),
                    in: RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Timeline milestones

/// Milestones along the course to shore, drawn from the existing week
/// notes. General information only; scan/test timing varies by place
/// and person, so rows say "often" / "usually" where the source does.
struct TimelineMilestonesView: View {
    @Environment(PregnancyStore.self) private var store

    private var profile: Profile { store.profile ?? Profile(dueDate: Date()) }

    private var currentWeek: Int {
        PregnancyLogic.clampedWeek(
            PregnancyLogic.gestationalAge(dueDate: profile.dueDate, on: Date()).weeks
        )
    }

    /// (week, title) — detail text is that week's existing note/tip.
    private let milestones: [(week: Int, title: String)] = [
        (4, "First light"),
        (8, "First appointment time"),
        (12, "End of the first trimester approaches"),
        (18, "Mid-pregnancy scan window"),
        (20, "Halfway there"),
        (24, "Glucose screening window"),
        (28, "Third trimester begins"),
        (32, "Signs of labour — ask your provider"),
        (37, "Early term"),
        (40, "Due-date week"),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SeaBannerView(
                    title: "Timeline",
                    subtitle: "Milestones from first light to the shore. General information only.",
                    systemImage: "calendar"
                )

                ForEach(milestones, id: \.week) { milestone in
                    milestoneRow(milestone)
                }

                Text("Timings for scans and tests vary by place and by person. Your care provider will tell you what applies to you.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                DisclaimerFooter()
            }
            .padding()
            .padding(.bottom, 24)
        }
        .seaScreenBackground()
        .navigationTitle("Timeline")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func milestoneRow(_ milestone: (week: Int, title: String)) -> some View {
        let info = PregnancyLogic.weekInfo(forWeeks: milestone.week)
        let reached = currentWeek >= milestone.week
        return HStack(alignment: .top, spacing: 12) {
            CurrentMarkerView(
                week: milestone.week,
                isCurrent: milestone.week == currentWeek,
                isSelected: reached,
                sea: PregnancyLogic.seaIndex(week: milestone.week)
            )
            VStack(alignment: .leading, spacing: 4) {
                Text("Week \(milestone.week) — \(milestone.title)")
                    .font(.headline)
                    .monospacedDigit()
                Text(info.note)
                    .font(.body)
                Text(info.tip)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if milestone.week == currentWeek {
                    Text("You are here")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(SeaPalette.teal)
                }
            }
            Spacer(minLength: 0)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SeaPalette.foam.opacity(0.55),
                    in: RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Guides by trimester

/// Existing week notes and tips grouped by trimester — the honest
/// version of article categories: no invented medical articles, every
/// row is the app's own general-information week content.
struct TrimesterGuidesView: View {
    @Environment(PregnancyStore.self) private var store

    private var profile: Profile { store.profile ?? Profile(dueDate: Date()) }

    private var currentWeek: Int {
        PregnancyLogic.clampedWeek(
            PregnancyLogic.gestationalAge(dueDate: profile.dueDate, on: Date()).weeks
        )
    }

    private let groups: [(title: String, weeks: ClosedRange<Int>)] = [
        ("First trimester", 4...13),
        ("Second trimester", 14...27),
        ("Third trimester", 28...40),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SeaBannerView(
                    title: "Guides by trimester",
                    subtitle: "Week notes and tips from Flow's week guides. General information only.",
                    systemImage: "book.fill"
                )

                ForEach(groups, id: \.title) { group in
                    VStack(alignment: .leading, spacing: 10) {
                        Text("\(group.title) · weeks \(group.weeks.lowerBound)–\(group.weeks.upperBound)")
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)

                        ForEach(Array(group.weeks), id: \.self) { week in
                            guideRow(week: week)
                        }
                    }
                }

                DisclaimerFooter()
            }
            .padding()
            .padding(.bottom, 24)
        }
        .seaScreenBackground()
        .navigationTitle("Guides by trimester")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func guideRow(week: Int) -> some View {
        let info = PregnancyLogic.weekInfo(forWeeks: week)
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("\(week) weeks pregnant")
                    .font(.body.weight(week == currentWeek ? .semibold : .regular))
                    .monospacedDigit()
                if week == currentWeek {
                    Text("You are here")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(SeaPalette.teal)
                }
                Spacer()
                Text(info.fruit.capitalized)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Text(info.note)
                .font(.subheadline)
            Text(info.tip)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SeaPalette.foam.opacity(0.55),
                    in: RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}
