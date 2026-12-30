import SwiftUI

// MARK: - Design system
//
// One idea for the whole app: a calm inner sea, and the baby is a pearl of
// light growing inside it (see SeaDesign.swift and DESIGN.md). Today is
// the living sea, Journey charts a course through three seas toward the
// shore, Log is the tide rising, Tools are shells and open water, names
// are pearls, and empty states are a quiet sea with a pearl waiting.
// Around that idea the app stays native-first, per the iOS HIG: sea-tinted
// semantic surfaces that adapt to Dark Mode, a deep-teal tint, SF text
// styles so Dynamic Type works everywhere, and grouped inset lists
// instead of bespoke card stacks. The baby is still shown at honest
// relative scale, and daily work screens stay fast, plain, and native
// inside their sea framing. Labels stay plain words — the sea carries the
// feeling, never riddles the user has to decode.

enum DesignSystem {
    /// Sea-tinted background behind grouped lists: foam in light mode,
    /// night-sea in dark.
    static var groupedBackground: Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.02, green: 0.09, blue: 0.13, alpha: 1)
                : UIColor(red: 0.93, green: 0.97, blue: 0.96, alpha: 1)
        })
    }
    /// Row background inside a grouped list: pearl in light mode, deep
    /// teal in dark, so rows read as calm surfaces on the water.
    static var groupedRowBackground: Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.05, green: 0.17, blue: 0.21, alpha: 1)
                : UIColor(red: 0.99, green: 0.98, blue: 0.94, alpha: 1)
        })
    }
    /// Hairlines and the timeline track.
    static var separator: Color { SeaPalette.teal.opacity(0.28) }
    /// Subtle fill for sea bands and the baby-size pearl.
    static var subtleFill: Color { SeaPalette.lagoon.opacity(0.18) }

    /// Weeks shown on the journey timeline.
    static let timelineWeeks = 4...40

    static func trimesterLabel(forWeek week: Int) -> String {
        switch week {
        case ..<14: return "First trimester"
        case 14..<28: return "Second trimester"
        default: return "Third trimester"
        }
    }

    static func clampedTimelineWeek(_ week: Int) -> Int {
        min(timelineWeeks.upperBound, max(timelineWeeks.lowerBound, week))
    }

    /// Characterful title type for the hero moments (week headline, kick
    /// count): SF Rounded at a Dynamic Type text style, so it scales with
    /// the user's text size like everything else. Body and list text stay
    /// plain SF.
    static var heroTitleFont: Font {
        Font.system(.largeTitle, design: .rounded).weight(.bold)
    }

    static var heroSubtitleFont: Font {
        Font.system(.title3, design: .rounded).weight(.semibold)
    }

    // One spacing/radius scale for every screen, so sea framing, rows,
    // and banners line up instead of drifting per view.
    static let spaceXS: CGFloat = 4
    static let spaceS: CGFloat = 8
    static let spaceM: CGFloat = 16
    static let spaceL: CGFloat = 24
    static let sceneRadius: CGFloat = 28
    static let minTarget: CGFloat = 44
}

/// The one primary-action style: deep-teal capsule, pearl label, 44pt
/// target. Used for the main action on a screen so it is findable in
/// 3 seconds; secondary actions stay plain native buttons.
struct SeaPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(SeaPalette.pearl)
            .frame(maxWidth: .infinity, minHeight: DesignSystem.minTarget)
            .background(SeaPalette.deepTeal, in: Capsule())
            .overlay(Capsule().strokeBorder(
                SeaPalette.lagoon.opacity(0.55), lineWidth: 1))
            .opacity(!isEnabled ? 0.4 : configuration.isPressed ? 0.75 : 1)
    }
}

// MARK: - Section header

/// Standard grouped-list section header. Lists already style plain text
/// headers correctly; this exists so call sites read consistently and any
/// future adjustment happens in one place.
struct ListSectionHeader: View {
    let title: String

    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.secondary)
            .textCase(.uppercase)
            .tracking(0.6)
            .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Empty state

/// Empty states are a quiet sea with a pearl waiting, teaching the next
/// action instead of just saying "nothing here". The system image is kept
/// in the initializer for call-site compatibility; the drawn sea scene
/// carries the meaning now.
struct EmptyStateView: View {
    let title: String
    let systemImage: String
    let message: String

    init(title: String, systemImage: String, message: String) {
        self.title = title
        self.systemImage = systemImage
        self.message = message
    }

    var body: some View {
        SeaEmptyStateView(title: title, message: message)
    }
}

// MARK: - Disclaimer

/// Shown wherever week-by-week or health-adjacent information appears.
struct DisclaimerFooter: View {
    var body: some View {
        Text("General information only — not medical advice. Sizes and milestones are averages; every pregnancy is different. Talk to your doctor or midwife about your own care, and seek urgent care for bleeding, severe pain, reduced baby movements, or other worrying symptoms.")
            .font(.footnote)
            .foregroundStyle(.secondary)
    }
}

// MARK: - Week journey timeline (the currents)

/// The course in miniature: weeks 4–40 on a single current, banded by sea
/// (shallow, deep, shoreward — the three trimesters), each week a pearl
/// in a turning current, the current week ringed in dawn gold. Tapping a
/// week selects it. Each week is a 44 pt touch target.
struct WeekJourneyTimeline: View {
    @Binding var selectedWeek: Int
    let currentWeek: Int
    /// When false the timeline is a read-only summary (used on Today).
    var isInteractive: Bool = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let columnWidth: CGFloat = 44

    /// (label, week count) for each sea band within weeks 4–40.
    private var bands: [(label: String, count: Int)] {
        [("Shallow sea", 10), ("Deep sea", 14), ("Shoreward", 13)]
    }

    /// Sea colour for a week: lagoon, teal, then dawn gold at the shore.
    private func seaColor(forWeek week: Int) -> Color {
        switch PregnancyLogic.seaIndex(week: week) {
        case 1: return SeaPalette.lagoon
        case 2: return SeaPalette.teal
        default: return SeaPalette.dawnGold
        }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 8) {
                    bandRow
                    trackRow
                }
                .padding(.vertical, 4)
            }
            .onAppear {
                proxy.scrollTo(DesignSystem.clampedTimelineWeek(currentWeek), anchor: .center)
            }
            .onChange(of: selectedWeek) { _, week in
                if reduceMotion {
                    proxy.scrollTo(week, anchor: .center)
                } else {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        proxy.scrollTo(week, anchor: .center)
                    }
                }
            }
        }
        .accessibilityElement(children: isInteractive ? .contain : .ignore)
        .accessibilityLabel(isInteractive
            ? "Journey currents timeline"
            : "Journey currents timeline. You are at week \(currentWeek) of 40.")
    }

    private var bandRow: some View {
        HStack(spacing: 0) {
            ForEach(Array(bands.enumerated()), id: \.offset) { index, band in
                Text(band.label)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .frame(width: columnWidth * CGFloat(band.count), height: 20)
                    .background(
                        seaColor(forWeek: [4, 14, 28][index]).opacity(0.18),
                        in: RoundedRectangle(cornerRadius: 6)
                    )
            }
        }
    }

    private var trackRow: some View {
        ZStack(alignment: .topLeading) {
            // The current the pearls drift along.
            Rectangle()
                .fill(SeaPalette.teal.opacity(0.35))
                .frame(height: 2)
                .padding(.top, 19)
                .padding(.horizontal, columnWidth / 2)

            HStack(spacing: 0) {
                ForEach(Array(DesignSystem.timelineWeeks), id: \.self) { week in
                    weekColumn(week)
                        .frame(width: columnWidth)
                        .id(week)
                }
            }
        }
    }

    @ViewBuilder
    private func weekColumn(_ week: Int) -> some View {
        let content = CurrentMarkerView(
            week: week,
            isCurrent: week == currentWeek,
            isSelected: isInteractive && week == selectedWeek,
            sea: PregnancyLogic.seaIndex(week: week)
        )
        .frame(minHeight: 44)
        .contentShape(Rectangle())

        if isInteractive {
            Button {
                selectedWeek = week
            } label: {
                content
            }
            .buttonStyle(.plain)
            .accessibilityLabel(accessibilityLabel(for: week))
            .accessibilityAddTraits(week == selectedWeek ? [.isSelected] : [])
        } else {
            content
        }
    }

    private func accessibilityLabel(for week: Int) -> String {
        var label = "Week \(week), \(DesignSystem.trimesterLabel(forWeek: week).lowercased())"
        if week == currentWeek { label += ", current week" }
        return label
    }
}

// MARK: - Baby size at relative scale (the pearl scale)

/// Shows the baby's approximate length as a pearl drawn to a consistent
/// scale (a 50 cm, full-term baby fills the frame), with a scale bar
/// underneath so the comparison stays honest rather than decorative.
struct BabySizeView: View {
    let info: WeekInfo
    let units: UnitSystem

    /// Diameter in points that represents 50 cm.
    private let fullScaleDiameter: CGFloat = 124
    private let fullScaleLengthCm: Double = 50

    private var diameter: CGFloat {
        let scaled = fullScaleDiameter * CGFloat(info.lengthCm / fullScaleLengthCm)
        return min(fullScaleDiameter, max(8, scaled))
    }

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    // Faint full-term outline the pearl grows toward.
                    Circle()
                        .strokeBorder(SeaPalette.teal.opacity(0.35),
                                      style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                        .frame(width: fullScaleDiameter, height: fullScaleDiameter)
                    pearl
                }
                .frame(width: fullScaleDiameter, height: fullScaleDiameter)

                scaleBar
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(info.fruit.capitalized)
                    .font(.headline)
                Text("\(PregnancyLogic.lengthString(cm: info.lengthCm, units: units)) · \(PregnancyLogic.babyWeightString(grams: info.weightGrams, units: units))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Label("Drawn to scale against a full-term baby. Comparisons are approximate.", systemImage: "ruler")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Baby is about the size of a \(info.fruit.lowercased()), approximately \(PregnancyLogic.lengthString(cm: info.lengthCm, units: units)) long and \(PregnancyLogic.babyWeightString(grams: info.weightGrams, units: units)).")
    }

    /// The pearl itself: lit from the upper left, iridescent rim.
    private var pearl: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(
                    colors: [Color.white, SeaPalette.pearl,
                             SeaPalette.foam, SeaPalette.lagoon.opacity(0.85)],
                    center: UnitPoint(x: 0.35, y: 0.32),
                    startRadius: 0,
                    endRadius: diameter * 0.78
                ))
            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [SeaPalette.dawnGold.opacity(0.85),
                                 SeaPalette.biolume.opacity(0.75),
                                 SeaPalette.lagoon.opacity(0.85)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
            Ellipse()
                .fill(Color.white.opacity(0.95))
                .frame(width: diameter * 0.30, height: diameter * 0.20)
                .offset(x: -diameter * 0.18, y: -diameter * 0.26)
        }
        .frame(width: diameter, height: diameter)
    }

    private var scaleBar: some View {
        VStack(alignment: .leading, spacing: 2) {
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(DesignSystem.separator)
                    .frame(width: fullScaleDiameter, height: 2)
                Rectangle()
                    .fill(SeaPalette.dawnGold)
                    .frame(width: diameter, height: 2)
            }
            HStack {
                Text("0")
                Spacer()
                Text(PregnancyLogic.lengthString(cm: fullScaleLengthCm, units: units))
            }
            .font(.caption2)
            .monospacedDigit()
            .foregroundStyle(.secondary)
            .frame(width: fullScaleDiameter)
        }
    }
}
