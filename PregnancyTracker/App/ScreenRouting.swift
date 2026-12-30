// ScreenRouting.swift — DEBUG-only launch-argument screen routing.
//
// Lets the cloud-Mac screenshot run (ci/build_ios.sh + ci/screens.txt)
// open every screen directly, e.g. `-screen kick`, with a safe sample
// profile so screenshots show a real, populated app. This exists ONLY
// in DEBUG builds and ONLY when the `-screen` launch argument is
// present: normal use never sees sample data, and the sample store
// writes to a throwaway temporary folder, never the user's data.

import Foundation

enum ScreenRoute: String, CaseIterable {
    case today, discover, tools, community, more
    case onboarding, sizeguide, timeline, guides, food
    case kick, contraction, log, checklists, names, birthplan, due
    case appointments, questions, settings

    /// Parses `-screen <name>` from launch arguments; nil in normal use.
    static var current: ScreenRoute? {
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-screen"),
              index + 1 < args.count else { return nil }
        return ScreenRoute(rawValue: args[index + 1].lowercased())
        #else
        return nil
        #endif
    }

    /// Tab index for tab-level routes; sub-screens open standalone.
    var tabIndex: Int? {
        switch self {
        case .today: return 0
        case .discover: return 1
        case .tools: return 2
        case .community: return 3
        case .more, .settings: return 4
        default: return nil
        }
    }
}

#if DEBUG
extension PregnancyStore {
    /// Screenshot sample: week 24, a few logs, one appointment, names,
    /// questions and checklists. DEBUG + launch argument only.
    static func screenshotSample() -> PregnancyStore {
        let cal = Calendar.current
        let now = Date()
        func daysAgo(_ n: Int) -> Date {
            cal.date(byAdding: .day, value: -n, to: now) ?? now
        }
        let due = cal.date(byAdding: .day, value: 16 * 7, to: now) ?? now
        let profile = Profile(
            name: "Sample",
            babyNickname: "Pearl",
            dueDate: due,
            reminderEnabled: false
        )
        let logs = (0..<5).map { offset in
            DailyLog(
                date: daysAgo(offset),
                mood: .good,
                energy: 4,
                sleepHours: 7.5,
                waterGlasses: 6,
                weightKg: 64.0 + Double(4 - offset) * 0.2,
                tookVitamins: true,
                journal: offset == 0 ? "Felt gentle kicks after lunch." : ""
            )
        }
        let data = AppData(
            profile: profile,
            logs: logs,
            kickSessions: [
                KickSession(
                    startedAt: daysAgo(1),
                    endedAt: daysAgo(1).addingTimeInterval(600),
                    kickTimes: (0..<10).map {
                        daysAgo(1).addingTimeInterval(Double($0) * 55)
                    }
                )
            ],
            appointments: [
                Appointment(
                    title: "Antenatal check",
                    provider: "Sample Clinic",
                    location: "Room 2",
                    date: cal.date(byAdding: .day, value: 6, to: now) ?? now,
                    reminderEnabled: false
                )
            ],
            checklistItems: AppData.defaultChecklistItems(),
            babyNames: [
                BabyName(name: "Noor", isFavorite: true),
                BabyName(name: "Mira"),
                BabyName(name: "Adam")
            ],
            doctorQuestions: [
                DoctorQuestion(text: "When should I book the next scan?")
            ],
            hasCompletedOnboarding: true
        )
        return PregnancyStore(
            directory: FileManager.default.temporaryDirectory
                .appendingPathComponent("FlowScreenshotSample", isDirectory: true),
            seededData: data
        )
    }
}
#endif
