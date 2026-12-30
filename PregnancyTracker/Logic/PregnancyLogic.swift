// PregnancyLogic.swift — pure date / stats / formatting logic, no UI.
//
// General information only. Nothing here diagnoses, sets thresholds, or
// advises an individual: kick and contraction stats are descriptive
// summaries of what the user timed, nothing more.
//
// All day maths goes through an injectable Calendar and works in whole
// calendar days (start-of-day), so results don't shift with the time of
// day the user opens the app or with daylight-saving changes.

import Foundation

/// Growth stages of the pearl of light that grows with the baby in the
/// inner sea: a first light in shallow water, gathering brightness as it
/// grows, until it shines at the shore.
enum PearlStage: Int, CaseIterable, Comparable {
    case firstLight, growingPearl, brightPearl, radiantPearl, shoreLight

    static func < (lhs: PearlStage, rhs: PearlStage) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    var label: String {
        switch self {
        case .firstLight: return "a first light in shallow water"
        case .growingPearl: return "a growing pearl"
        case .brightPearl: return "a bright pearl"
        case .radiantPearl: return "a radiant pearl"
        case .shoreLight: return "a pearl shining at the shore"
        }
    }
}

/// Growth stages of the drawn baby figure. General, illustrative
/// stages only — not a medical model of an individual baby.
enum BabyStage: Int, CaseIterable, Comparable {
    case earlyForm, formingBaby, curledBaby, growingBaby, readyBaby

    static func < (lhs: BabyStage, rhs: BabyStage) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    var label: String {
        switch self {
        case .earlyForm: return "an early curled form"
        case .formingBaby: return "a small forming baby"
        case .curledBaby: return "a curled baby"
        case .growingBaby: return "a growing curled baby"
        case .readyBaby: return "a curled baby, nearly ready for the shore"
        }
    }
}

enum PregnancyLogic {

    /// Conventional length of pregnancy used for due-date maths.
    static let fullTermDays = 280

    // MARK: - Due date / LMP

    /// Estimated due date: 280 days after the first day of the last period.
    static func dueDate(fromLMP lmp: Date, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: fullTermDays, to: calendar.startOfDay(for: lmp))
            ?? lmp.addingTimeInterval(Double(fullTermDays) * 86_400)
    }

    /// LMP-equivalent day 0, back-calculated from a known due date.
    static func lmpDate(fromDueDate due: Date, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: -fullTermDays, to: calendar.startOfDay(for: due))
            ?? due.addingTimeInterval(-Double(fullTermDays) * 86_400)
    }

    // MARK: - Gestational age

    /// Whole calendar days from `from` to `to` (negative if `to` is earlier).
    static func daysBetween(_ from: Date, _ to: Date, calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: from)
        let end = calendar.startOfDay(for: to)
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }

    /// Gestational age on a given day, derived from the due date.
    /// Clamped at 0 before day 0; may exceed 40 weeks past the due date.
    static func gestationalAge(dueDate: Date,
                               on date: Date = Date(),
                               calendar: Calendar = .current) -> (weeks: Int, days: Int) {
        let totalDays = max(0, fullTermDays - daysBetween(date, dueDate, calendar: calendar))
        return (weeks: totalDays / 7, days: totalDays % 7)
    }

    /// Days remaining until the due date; negative once past it.
    static func daysUntilDue(dueDate: Date,
                             on date: Date = Date(),
                             calendar: Calendar = .current) -> Int {
        daysBetween(date, dueDate, calendar: calendar)
    }

    /// 1 for weeks ≤ 13, 2 for weeks ≤ 27, otherwise 3.
    static func trimester(weeks: Int) -> Int {
        switch weeks {
        case ...13: return 1
        case ...27: return 2
        default: return 3
        }
    }

    static func trimesterLabel(weeks: Int) -> String {
        switch trimester(weeks: weeks) {
        case 1: return "First trimester"
        case 2: return "Second trimester"
        default: return "Third trimester"
        }
    }

    /// Fraction of the 280 days elapsed, clamped to 0...1 for progress UI.
    static func progressFraction(dueDate: Date,
                                 on date: Date = Date(),
                                 calendar: Calendar = .current) -> Double {
        let elapsed = Double(fullTermDays - daysBetween(date, dueDate, calendar: calendar))
        return min(1, max(0, elapsed / Double(fullTermDays)))
    }

    // MARK: - Week-by-week information

    /// The published week table covers weeks 4–40; clamp lookups into it.
    static func clampedWeek(_ week: Int) -> Int { min(40, max(4, week)) }

    static func weekInfo(forWeeks weeks: Int) -> WeekInfo {
        WeekData.info(forWeek: weeks)
    }

    // MARK: - Pearl and sea

    /// Growth stage of the pearl for a gestational week. Monotonic:
    /// first light, then growing, bright, and radiant pearl, and shore
    /// light near term. Weeks outside 4...40 clamp to the ends.
    static func pearlStage(week: Int) -> PearlStage {
        switch clampedWeek(week) {
        case ..<9: return .firstLight
        case ..<16: return .growingPearl
        case ..<27: return .brightPearl
        case ..<36: return .radiantPearl
        default: return .shoreLight
        }
    }

    /// Pearl diameter as a fraction of its full-term size, from approximate
    /// baby length. Compressed (square root) so the first trimester is
    /// visible; the honest to-scale comparison lives in `BabySizeView`.
    /// Monotonic in length, clamped to 0.08...1 — a small pearl of light
    /// is always visible, and it never outgrows the scene.
    static func pearlDiameterFraction(lengthCm: Double) -> Double {
        let fullTermCm = 51.2
        let fraction = min(1, max(0, lengthCm / fullTermCm))
        return 0.08 + 0.92 * fraction.squareRoot()
    }

    /// How deep the inner sea is at a gestational week, 0...1 across
    /// weeks 4...40: shallow bright water at first, deepening steadily
    /// as the pearl grows toward the shore. Monotonic; weeks outside
    /// 4...40 clamp to the ends.
    static func seaDepthFraction(week: Int) -> Double {
        Double(clampedWeek(week) - 4) / 36
    }

    /// Which sea the week belongs to: 1 shallow, 2 deep, 3 shoreward,
    /// matching the three trimesters.
    static func seaIndex(week: Int) -> Int { trimester(weeks: week) }

    // MARK: - Growing baby figure

    /// Illustrative stage for the drawn baby. Monotonic across weeks;
    /// weeks outside 4...40 clamp to the ends.
    static func babyStage(week: Int) -> BabyStage {
        switch clampedWeek(week) {
        case ..<9: return .earlyForm
        case ..<15: return .formingBaby
        case ..<24: return .curledBaby
        case ..<34: return .growingBaby
        default: return .readyBaby
        }
    }

    /// Baby figure scale as a fraction of its full-term drawn size,
    /// from approximate length. Square-root compressed like the pearl
    /// so early weeks stay visible; monotonic, clamped 0.22...1.
    /// The honest to-scale comparison stays in the size guide text.
    static func babyScaleFraction(lengthCm: Double) -> Double {
        let fraction = min(1, max(0, lengthCm / 51.2))
        return 0.22 + 0.78 * fraction.squareRoot()
    }

    // MARK: - Day and night

    /// Clock hours the Auto appearance treats as day: 06:00–18:59
    /// local time. Approximate by the clock on purpose — no location
    /// permission, no sunrise/sunset lookup.
    static let dayStartHour = 6
    static let nightStartHour = 19

    static func isNight(hour: Int) -> Bool {
        let h = ((hour % 24) + 24) % 24
        return h < dayStartHour || h >= nightStartHour
    }

    /// Whether the sea should be the night sea for a mode at an hour.
    /// Day is never night, Night always is, Auto follows the clock.
    static func resolvedIsNight(mode: AppearanceMode, hour: Int) -> Bool {
        switch mode {
        case .system: return isNight(hour: hour)
        case .light: return false
        case .dark: return true
        }
    }

    // MARK: - Kick stats (descriptive only — no targets, no advice)

    /// Summary of a finished (or in-progress) kick session. Duration runs
    /// to `endedAt`, or to the last recorded kick if the session was never
    /// explicitly ended, so a forgotten timer doesn't inflate the rate.
    static func kickStats(session: KickSession)
        -> (count: Int, durationSeconds: Double, kicksPerHour: Double?, timeToTenthSeconds: Double?) {
        let sorted = session.kickTimes.sorted()
        let end = session.endedAt ?? sorted.last ?? session.startedAt
        let duration = max(0, end.timeIntervalSince(session.startedAt))
        let perHour: Double? = duration > 0
            ? Double(sorted.count) / (duration / 3_600)
            : nil
        return (count: sorted.count,
                durationSeconds: duration,
                kicksPerHour: perHour,
                timeToTenthSeconds: session.timeToTenthKickSeconds)
    }

    // MARK: - Contraction stats (descriptive only — no thresholds)

    /// `averageGapSeconds` is start-to-start, the way contraction timing
    /// is conventionally described. Averages are nil when there is not
    /// enough recorded data (no finished contractions / fewer than two).
    static func contractionStats(session: ContractionSession)
        -> (count: Int, averageDurationSeconds: Double?, averageGapSeconds: Double?) {
        let items = session.contractions.sorted { $0.startedAt < $1.startedAt }
        let durations = items.compactMap { contraction -> Double? in
            guard let endedAt = contraction.endedAt else { return nil }
            return max(0, endedAt.timeIntervalSince(contraction.startedAt))
        }
        let gaps: [Double] = zip(items.dropFirst(), items).map {
            max(0, $0.0.startedAt.timeIntervalSince($0.1.startedAt))
        }
        func average(_ values: [Double]) -> Double? {
            values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
        }
        return (count: items.count,
                averageDurationSeconds: average(durations),
                averageGapSeconds: average(gaps))
    }

    // MARK: - Unit conversion

    static func kgToLb(_ kg: Double) -> Double { kg * 2.204_622_621_8 }
    static func lbToKg(_ lb: Double) -> Double { lb / 2.204_622_621_8 }
    static func cmToInches(_ cm: Double) -> Double { cm / 2.54 }
    static func inchesToCm(_ inches: Double) -> Double { inches * 2.54 }

    // MARK: - Formatting

    /// Body weight, e.g. "64.8 kg" / "142.9 lb".
    static func weightString(kg: Double, units: UnitSystem) -> String {
        switch units {
        case .metric: return String(format: "%.1f kg", kg)
        case .imperial: return String(format: "%.1f lb", kgToLb(kg))
        }
    }

    /// Baby length, e.g. "about 25.7 cm" / "about 10.1 in".
    /// "About" because week-table sizes are approximations.
    static func lengthString(cm: Double, units: UnitSystem) -> String {
        switch units {
        case .metric: return String(format: "about %.1f cm", cm)
        case .imperial: return String(format: "about %.1f in", cmToInches(cm))
        }
    }

    /// Baby weight, e.g. "about 300 g", "about 3.46 kg",
    /// "about 10.6 oz", "about 7 lb 10 oz".
    static func babyWeightString(grams: Double, units: UnitSystem) -> String {
        switch units {
        case .metric:
            return grams < 1_000
                ? String(format: "about %.0f g", grams)
                : String(format: "about %.2f kg", grams / 1_000)
        case .imperial:
            let ounces = grams / 28.349_523_125
            if ounces < 16 {
                return String(format: "about %.1f oz", ounces)
            }
            let pounds = Int(ounces) / 16
            let rest = ounces - Double(pounds * 16)
            return String(format: "about %d lb %.0f oz", pounds, rest)
        }
    }

    /// Timer-style duration: "4:32", or "1:04:32" past an hour.
    static func durationString(seconds: Double) -> String {
        let total = Int(max(0, seconds).rounded())
        let hours = total / 3_600
        let minutes = (total % 3_600) / 60
        let secs = total % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        }
        return String(format: "%d:%02d", minutes, secs)
    }
}
