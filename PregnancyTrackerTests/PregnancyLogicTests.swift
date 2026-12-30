// PregnancyLogicTests.swift — due-date math, gestational age, stats,
// onboarding, deletion, export, upsert, and food search.
// Run with ⌘U in Xcode on a Mac (not run on Linux — no Xcode there).

import XCTest
@testable import PregnancyTracker

final class PregnancyLogicTests: XCTestCase {

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    private func date(year: Int, month: Int, day: Int, hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(
            year: year, month: month, day: day, hour: hour
        ))!
    }

    private func makeStore() -> PregnancyStore {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("PregnancyTrackerTests-\(UUID().uuidString)")
        return PregnancyStore(directory: directory)
    }

    private func makeProfile(dueDate: Date) -> Profile {
        return Profile(name: "Test", dueDate: dueDate)
    }

    // MARK: - Due date math

    func testDueDateIs280DaysAfterLMP() {
        let lmp = date(year: 2026, month: 1, day: 1)
        // dueDate works in whole calendar days (start-of-day), so measure
        // from start-of-day too, in the same fixed calendar — measuring
        // from noon in a different timezone truncates to 279 days.
        let due = PregnancyLogic.dueDate(fromLMP: lmp, calendar: calendar)
        let days = calendar.dateComponents(
            [.day], from: calendar.startOfDay(for: lmp), to: due
        ).day
        XCTAssertEqual(days, 280)
    }

    func testGestationalAgeAtKnownPoints() {
        let lmp = date(year: 2026, month: 1, day: 1)
        let due = PregnancyLogic.dueDate(fromLMP: lmp)

        let atLMP = PregnancyLogic.gestationalAge(dueDate: due, on: lmp)
        XCTAssertEqual(atLMP.weeks, 0)
        XCTAssertEqual(atLMP.days, 0)

        let tenWeeks = calendar.date(byAdding: .day, value: 70, to: lmp)!
        let age = PregnancyLogic.gestationalAge(dueDate: due, on: tenWeeks)
        XCTAssertEqual(age.weeks, 10)
        XCTAssertEqual(age.days, 0)

        let tenWeeksThreeDays = calendar.date(byAdding: .day, value: 73, to: lmp)!
        let age2 = PregnancyLogic.gestationalAge(dueDate: due, on: tenWeeksThreeDays)
        XCTAssertEqual(age2.weeks, 10)
        XCTAssertEqual(age2.days, 3)

        let onDueDate = PregnancyLogic.gestationalAge(dueDate: due, on: due)
        XCTAssertEqual(onDueDate.weeks, 40)
        XCTAssertEqual(onDueDate.days, 0)
    }

    func testGestationalAgePastDueDate() {
        let due = date(year: 2026, month: 10, day: 8)
        let tenDaysLate = calendar.date(byAdding: .day, value: 10, to: due)!
        let age = PregnancyLogic.gestationalAge(dueDate: due, on: tenDaysLate)
        XCTAssertEqual(age.weeks, 41)
        XCTAssertEqual(age.days, 3)
    }

    func testDaysUntilDue() {
        let due = date(year: 2026, month: 10, day: 8)
        let weekBefore = calendar.date(byAdding: .day, value: -7, to: due)!
        XCTAssertEqual(PregnancyLogic.daysUntilDue(dueDate: due, on: weekBefore), 7)
        XCTAssertEqual(PregnancyLogic.daysUntilDue(dueDate: due, on: due), 0)

        let threeDaysLate = calendar.date(byAdding: .day, value: 3, to: due)!
        XCTAssertEqual(PregnancyLogic.daysUntilDue(dueDate: due, on: threeDaysLate), -3)
    }

    func testTrimesterBoundaries() {
        XCTAssertEqual(PregnancyLogic.trimester(weeks: 4), 1)
        XCTAssertEqual(PregnancyLogic.trimester(weeks: 13), 1)
        XCTAssertEqual(PregnancyLogic.trimester(weeks: 14), 2)
        XCTAssertEqual(PregnancyLogic.trimester(weeks: 27), 2)
        XCTAssertEqual(PregnancyLogic.trimester(weeks: 28), 3)
        XCTAssertEqual(PregnancyLogic.trimester(weeks: 40), 3)
    }

    func testWeekInfoClampsToSupportedRange() {
        // Week content exists for the supported range and clamps outside it
        // rather than crashing or returning nothing for early/late weeks.
        XCTAssertEqual(PregnancyLogic.weekInfo(forWeeks: 4).week, 4)
        XCTAssertEqual(PregnancyLogic.weekInfo(forWeeks: 40).week, 40)
        XCTAssertEqual(PregnancyLogic.weekInfo(forWeeks: 1).week, 4)
        XCTAssertEqual(PregnancyLogic.weekInfo(forWeeks: 45).week, 40)
    }

    func testProgressFraction() {
        let due = date(year: 2026, month: 10, day: 8)
        let halfway = calendar.date(byAdding: .day, value: -140, to: due)!
        XCTAssertEqual(
            PregnancyLogic.progressFraction(dueDate: due, on: halfway),
            0.5, accuracy: 0.01
        )
        XCTAssertEqual(
            PregnancyLogic.progressFraction(dueDate: due, on: due),
            1.0, accuracy: 0.01
        )
    }

    // MARK: - Pearl and sea

    func testPearlStageIsMonotonicAcrossWeeks() {
        var previous = PearlStage.firstLight
        for week in 4...40 {
            let stage = PregnancyLogic.pearlStage(week: week)
            XCTAssertGreaterThanOrEqual(stage, previous, "week \(week)")
            previous = stage
        }
    }

    func testPearlStageBoundariesAndClamping() {
        XCTAssertEqual(PregnancyLogic.pearlStage(week: 4), .firstLight)
        XCTAssertEqual(PregnancyLogic.pearlStage(week: 8), .firstLight)
        XCTAssertEqual(PregnancyLogic.pearlStage(week: 9), .growingPearl)
        XCTAssertEqual(PregnancyLogic.pearlStage(week: 15), .growingPearl)
        XCTAssertEqual(PregnancyLogic.pearlStage(week: 16), .brightPearl)
        XCTAssertEqual(PregnancyLogic.pearlStage(week: 26), .brightPearl)
        XCTAssertEqual(PregnancyLogic.pearlStage(week: 27), .radiantPearl)
        XCTAssertEqual(PregnancyLogic.pearlStage(week: 35), .radiantPearl)
        XCTAssertEqual(PregnancyLogic.pearlStage(week: 36), .shoreLight)
        XCTAssertEqual(PregnancyLogic.pearlStage(week: 40), .shoreLight)
        // Weeks outside the supported range clamp to the ends.
        XCTAssertEqual(PregnancyLogic.pearlStage(week: 0), .firstLight)
        XCTAssertEqual(PregnancyLogic.pearlStage(week: 45), .shoreLight)
        for stage in PearlStage.allCases {
            XCTAssertFalse(stage.label.isEmpty)
        }
    }

    func testPearlDiameterFractionGrowsMonotonicallyWithLength() {
        var previous = 0.0
        for info in WeekData.all {
            let fraction = PregnancyLogic.pearlDiameterFraction(lengthCm: info.lengthCm)
            XCTAssertGreaterThanOrEqual(fraction, previous, "week \(info.week)")
            previous = fraction
        }
        XCTAssertLessThan(
            PregnancyLogic.pearlDiameterFraction(lengthCm: 1),
            PregnancyLogic.pearlDiameterFraction(lengthCm: 50)
        )
    }

    func testPearlDiameterFractionBoundsAndClamping() {
        // A visible pearl-of-light floor, full size at full term, never beyond.
        XCTAssertEqual(PregnancyLogic.pearlDiameterFraction(lengthCm: 0), 0.08, accuracy: 0.001)
        XCTAssertEqual(PregnancyLogic.pearlDiameterFraction(lengthCm: -5), 0.08, accuracy: 0.001)
        XCTAssertEqual(PregnancyLogic.pearlDiameterFraction(lengthCm: 51.2), 1.0, accuracy: 0.001)
        XCTAssertEqual(
            PregnancyLogic.pearlDiameterFraction(lengthCm: 80),
            PregnancyLogic.pearlDiameterFraction(lengthCm: 51.2),
            accuracy: 0.001
        )
        for info in WeekData.all {
            let fraction = PregnancyLogic.pearlDiameterFraction(lengthCm: info.lengthCm)
            XCTAssertGreaterThanOrEqual(fraction, 0, "week \(info.week)")
            XCTAssertLessThanOrEqual(fraction, 1, "week \(info.week)")
        }
    }

    func testSeaDepthFractionIsMonotonicAcrossWeeks() {
        var previous = 0.0
        for week in 4...40 {
            let depth = PregnancyLogic.seaDepthFraction(week: week)
            XCTAssertGreaterThanOrEqual(depth, previous, "week \(week)")
            previous = depth
        }
    }

    func testSeaDepthFractionBoundsAndClamping() {
        XCTAssertEqual(PregnancyLogic.seaDepthFraction(week: 4), 0, accuracy: 0.001)
        XCTAssertEqual(PregnancyLogic.seaDepthFraction(week: 40), 1, accuracy: 0.001)
        XCTAssertEqual(PregnancyLogic.seaDepthFraction(week: 22), 0.5, accuracy: 0.001)
        // Weeks outside the supported range clamp to the ends.
        XCTAssertEqual(PregnancyLogic.seaDepthFraction(week: 0), 0, accuracy: 0.001)
        XCTAssertEqual(PregnancyLogic.seaDepthFraction(week: 45), 1, accuracy: 0.001)
        for week in 4...40 {
            let depth = PregnancyLogic.seaDepthFraction(week: week)
            XCTAssertGreaterThanOrEqual(depth, 0, "week \(week)")
            XCTAssertLessThanOrEqual(depth, 1, "week \(week)")
        }
    }

    func testSeaIndexMatchesTrimester() {
        for week in [4, 13, 14, 27, 28, 40] {
            XCTAssertEqual(
                PregnancyLogic.seaIndex(week: week),
                PregnancyLogic.trimester(weeks: week),
                "week \(week)"
            )
        }
        XCTAssertEqual(PregnancyLogic.seaIndex(week: 4), 1)   // shallow sea
        XCTAssertEqual(PregnancyLogic.seaIndex(week: 20), 2)  // deep sea
        XCTAssertEqual(PregnancyLogic.seaIndex(week: 40), 3)  // shoreward sea
    }

    // MARK: - Growing baby + day/night

    func testBabyStageIsMonotonicAcrossWeeks() {
        var previous = PregnancyLogic.babyStage(week: 4)
        for week in 5...40 {
            let stage = PregnancyLogic.babyStage(week: week)
            XCTAssertGreaterThanOrEqual(stage, previous, "week \(week)")
            previous = stage
        }
        XCTAssertEqual(PregnancyLogic.babyStage(week: 4), .earlyForm)
        XCTAssertEqual(PregnancyLogic.babyStage(week: 40), .readyBaby)
        XCTAssertEqual(PregnancyLogic.babyStage(week: 1), .earlyForm)
        XCTAssertEqual(PregnancyLogic.babyStage(week: 45), .readyBaby)
    }

    func testBabyScaleFractionGrowsMonotonicallyWithLength() {
        var previous = PregnancyLogic.babyScaleFraction(lengthCm: 0)
        for length in stride(from: 1.0, through: 55.0, by: 1.0) {
            let scale = PregnancyLogic.babyScaleFraction(lengthCm: length)
            XCTAssertGreaterThanOrEqual(scale, previous, "length \(length)")
            XCTAssertGreaterThanOrEqual(scale, 0.22)
            XCTAssertLessThanOrEqual(scale, 1)
            previous = scale
        }
        XCTAssertEqual(PregnancyLogic.babyScaleFraction(lengthCm: 51.2), 1, accuracy: 0.001)
        XCTAssertEqual(PregnancyLogic.babyScaleFraction(lengthCm: -5), 0.22, accuracy: 0.001)
    }

    func testDayNightHours() {
        // Day sea 06:00-18:59, night sea otherwise.
        XCTAssertTrue(PregnancyLogic.isNight(hour: 0))
        XCTAssertTrue(PregnancyLogic.isNight(hour: 5))
        XCTAssertFalse(PregnancyLogic.isNight(hour: 6))
        XCTAssertFalse(PregnancyLogic.isNight(hour: 12))
        XCTAssertFalse(PregnancyLogic.isNight(hour: 18))
        XCTAssertTrue(PregnancyLogic.isNight(hour: 19))
        XCTAssertTrue(PregnancyLogic.isNight(hour: 23))
        XCTAssertTrue(PregnancyLogic.isNight(hour: 24))
        XCTAssertFalse(PregnancyLogic.isNight(hour: -6))
    }

    func testResolvedDayNightModes() {
        // Auto follows the clock; Day/Night pin the sea.
        XCTAssertFalse(PregnancyLogic.resolvedIsNight(mode: .system, hour: 10))
        XCTAssertTrue(PregnancyLogic.resolvedIsNight(mode: .system, hour: 22))
        XCTAssertFalse(PregnancyLogic.resolvedIsNight(mode: .light, hour: 22))
        XCTAssertTrue(PregnancyLogic.resolvedIsNight(mode: .dark, hour: 10))
    }

    // MARK: - Unit formatting

    func testWeightStringRespectsUnits() {
        let metric = PregnancyLogic.weightString(kg: 70, units: .metric)
        let imperial = PregnancyLogic.weightString(kg: 70, units: .imperial)
        XCTAssertTrue(metric.contains("70"))
        XCTAssertNotEqual(metric, imperial)
    }

    func testLengthAndBabyWeightStringsRespectUnits() {
        XCTAssertNotEqual(
            PregnancyLogic.lengthString(cm: 30, units: .metric),
            PregnancyLogic.lengthString(cm: 30, units: .imperial)
        )
        XCTAssertNotEqual(
            PregnancyLogic.babyWeightString(grams: 1000, units: .metric),
            PregnancyLogic.babyWeightString(grams: 1000, units: .imperial)
        )
    }

    // MARK: - Kick stats

    func testKickStats() {
        let start = date(year: 2026, month: 6, day: 1, hour: 9)
        // 10 kicks, one every 6 minutes; session ends at 60 minutes.
        let kickTimes = (1...10).map {
            start.addingTimeInterval(Double($0) * 360)
        }
        let session = KickSession(
            id: UUID(),
            startedAt: start,
            endedAt: start.addingTimeInterval(3600),
            kickTimes: kickTimes
        )
        let stats = PregnancyLogic.kickStats(session: session)
        XCTAssertEqual(stats.count, 10)
        XCTAssertEqual(stats.durationSeconds, 3600, accuracy: 1)
        XCTAssertEqual(stats.kicksPerHour ?? -1, 10, accuracy: 0.1)
        XCTAssertEqual(stats.timeToTenthSeconds ?? -1, 3600, accuracy: 1)
    }

    func testKickStatsWithFewKicksHasNoTimeToTenth() {
        let start = date(year: 2026, month: 6, day: 1, hour: 9)
        let session = KickSession(
            id: UUID(),
            startedAt: start,
            endedAt: start.addingTimeInterval(600),
            kickTimes: [start.addingTimeInterval(60), start.addingTimeInterval(300)]
        )
        let stats = PregnancyLogic.kickStats(session: session)
        XCTAssertEqual(stats.count, 2)
        XCTAssertNil(stats.timeToTenthSeconds)
    }

    // MARK: - Contraction stats

    func testContractionStats() {
        let start = date(year: 2026, month: 6, day: 1, hour: 9)
        // Three 60-second contractions starting 5 minutes apart.
        let contractions = (0..<3).map { index in
            Contraction(
                id: UUID(),
                startedAt: start.addingTimeInterval(Double(index) * 300),
                endedAt: start.addingTimeInterval(Double(index) * 300 + 60)
            )
        }
        let session = ContractionSession(
            id: UUID(), startedAt: start, contractions: contractions
        )
        let stats = PregnancyLogic.contractionStats(session: session)
        XCTAssertEqual(stats.count, 3)
        XCTAssertEqual(stats.averageDurationSeconds ?? -1, 60, accuracy: 1)
        // Gap is start-to-start: contractions begin 300 seconds apart.
        XCTAssertEqual(stats.averageGapSeconds ?? -1, 300, accuracy: 1)
    }

    func testContractionStatsEmptySession() {
        let session = ContractionSession(
            id: UUID(), startedAt: Date(), contractions: []
        )
        let stats = PregnancyLogic.contractionStats(session: session)
        XCTAssertEqual(stats.count, 0)
        XCTAssertNil(stats.averageDurationSeconds)
        XCTAssertNil(stats.averageGapSeconds)
    }

    // MARK: - Store: onboarding, upsert, deletion

    func testCompleteOnboardingCreatesChecklist() {
        let store = makeStore()
        XCTAssertFalse(store.isOnboarded)

        store.completeOnboarding(profile: makeProfile(dueDate: date(year: 2026, month: 10, day: 8)))

        XCTAssertTrue(store.isOnboarded)
        XCTAssertFalse(store.data.checklistItems.isEmpty)
        // Created items cover every checklist kind.
        for kind in ChecklistKind.allCases {
            XCTAssertTrue(
                store.data.checklistItems.contains { $0.kind == kind },
                "Missing checklist items for \(kind)"
            )
        }
    }

    func testUpsertLogSameDayReplacesInsteadOfDuplicating() {
        let store = makeStore()
        store.completeOnboarding(profile: makeProfile(dueDate: date(year: 2026, month: 10, day: 8)))

        var morning = DailyLog(date: date(year: 2026, month: 6, day: 1, hour: 8))
        morning.waterGlasses = 2
        store.upsertLog(morning)

        var evening = DailyLog(date: date(year: 2026, month: 6, day: 1, hour: 20))
        evening.waterGlasses = 6
        store.upsertLog(evening)

        XCTAssertEqual(store.data.logs.count, 1)
        XCTAssertEqual(store.log(for: date(year: 2026, month: 6, day: 1))?.waterGlasses, 6)
    }

    func testDeleteAllDataResetsToFreshInstall() {
        let store = makeStore()
        store.completeOnboarding(profile: makeProfile(dueDate: date(year: 2026, month: 10, day: 8)))
        var log = DailyLog(date: Date())
        log.journal = "Private note"
        store.upsertLog(log)
        store.addBabyName(name: "Test Name", note: "")
        XCTAssertTrue(store.isOnboarded)

        store.deleteAllData()

        XCTAssertFalse(store.isOnboarded)
        XCTAssertTrue(store.data.logs.isEmpty)
        XCTAssertTrue(store.data.babyNames.isEmpty)
        XCTAssertTrue(store.data.checklistItems.isEmpty)
        XCTAssertTrue(store.data.appointments.isEmpty)
        XCTAssertTrue(store.data.birthPlan.isEmpty)
    }

    // MARK: - Export

    func testExportJSONDecodesBackToAppData() throws {
        let store = makeStore()
        store.completeOnboarding(profile: makeProfile(dueDate: date(year: 2026, month: 10, day: 8)))
        var log = DailyLog(date: date(year: 2026, month: 6, day: 1))
        log.journal = "Felt the baby move"
        store.upsertLog(log)

        let data = try XCTUnwrap(store.exportJSON())
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode(AppData.self, from: data)
        XCTAssertEqual(decoded.logs.count, 1)
        XCTAssertEqual(decoded.logs.first?.journal, "Felt the baby move")
        XCTAssertTrue(decoded.hasCompletedOnboarding)
    }

    func testExportCSVHeaderAndEscaping() {
        let store = makeStore()
        store.completeOnboarding(profile: makeProfile(dueDate: date(year: 2026, month: 10, day: 8)))
        var log = DailyLog(date: date(year: 2026, month: 6, day: 1))
        log.journal = "Tired, but \"okay\"\nSecond line"
        store.upsertLog(log)

        let csv = store.exportCSV()
        let lines = csv.components(separatedBy: "\n")
        XCTAssertFalse(lines.isEmpty)
        XCTAssertTrue(lines[0].lowercased().contains("date"))
        // Commas, quotes, and newlines in the journal must be CSV-escaped:
        // the field is quoted and inner quotes are doubled.
        XCTAssertTrue(csv.contains("\"\"okay\"\""))
    }

    // MARK: - Food safety search

    func testFoodSearchFindsKnownItem() throws {
        let first = try XCTUnwrap(FoodSafety.all.first)
        let results = FoodSafety.search(first.name)
        XCTAssertTrue(results.contains { $0.name == first.name })
    }

    func testFoodSearchEmptyQueryReturnsAll() {
        XCTAssertEqual(FoodSafety.search("").count, FoodSafety.all.count)
    }

    func testFoodSearchNoMatchReturnsEmpty() {
        XCTAssertTrue(FoodSafety.search("zzz-no-such-food-zzz").isEmpty)
    }
}
