import SwiftUI

@main
struct PregnancyTrackerApp: App {
    @State private var store: PregnancyStore = {
        #if DEBUG
        // Screenshot runs only: `-screen <name>` uses sample data.
        if ScreenRoute.current != nil {
            return PregnancyStore.screenshotSample()
        }
        #endif
        return PregnancyStore()
    }()
    /// Ticks every minute so Auto appearance crosses into the night
    /// sea (and back) while the app stays open.
    @State private var now = Date()

    private var isNight: Bool {
        PregnancyLogic.resolvedIsNight(
            mode: store.profile?.appearance ?? .system,
            hour: Calendar.current.component(.hour, from: now)
        )
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                // One appearance control for the whole app: Auto follows
                // the local clock (day sea 06:00–18:59, night sea
                // otherwise — approximate by clock, not location),
                // Day and Night pin the sea. Reconciles the old
                // System/Light/Dark setting; saved values decode as-is.
                .preferredColorScheme(isNight ? .dark : .light)
                .animation(.easeInOut(duration: 0.6), value: isNight)
                .task {
                    while !Task.isCancelled {
                        try? await Task.sleep(for: .seconds(60))
                        now = Date()
                    }
                }
        }
    }
}
