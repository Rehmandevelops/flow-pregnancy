import SwiftUI

/// Top-level structure for Flow. Plain tab names — Today, Discover,
/// Tools, Community, More — with sea-flavoured symbols. Structure learned
/// from a reference app's tab layout; Community is real local sharing
/// (no forum/account) and More replaces any paywall (none exists). Each tab owns its own
/// `NavigationStack`, so pushes and sheets stay scoped to the tab they
/// started in. RootView owns only the tab bar, the onboarding gate, and
/// the store error alert.
struct RootView: View {
    @Environment(PregnancyStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showError = false
    @State private var selectedTab = 0

    /// Non-nil only in DEBUG screenshot runs (`-screen <name>`).
    private var screenshotRoute: ScreenRoute? {
        if let route = ScreenRoute.current, route.tabIndex == nil {
            return route
        }
        return nil
    }

    var body: some View {
        Group {
            if let route = screenshotRoute {
                // Screenshot run: open the named screen directly.
                routedScreen(route)
            } else if store.isOnboarded {
                TabView(selection: $selectedTab) {
                    TodayView()
                        .tabItem { Label("Today", systemImage: "water.waves") }
                        .tag(0)
                    DiscoverView()
                        .tabItem { Label("Discover", systemImage: "safari.fill") }
                        .tag(1)
                    ToolsView()
                        .tabItem { Label("Tools", systemImage: "lifepreserver.fill") }
                        .tag(2)
                    CommunityView()
                        .tabItem { Label("Community", systemImage: "person.2.fill") }
                        .tag(3)
                    MoreView()
                        .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
                        .tag(4)
                }
                .onAppear {
                    if let tab = ScreenRoute.current?.tabIndex {
                        selectedTab = tab
                    }
                }
                .tint(SeaPalette.teal)
                .toolbarBackground(.regularMaterial, for: .tabBar)
                .toolbarBackgroundVisibility(.visible, for: .tabBar)
            } else {
                OnboardingView()
            }
        }
        .animation(reduceMotion ? nil : .default, value: store.isOnboarded)
        .alert("Something went wrong", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(store.lastError ?? "Please try again.")
        }
        .onChange(of: store.lastError) { _, newValue in
            if newValue != nil { showError = true }
        }
    }
}


extension RootView {
    /// Screenshot-only direct screen opening (`-screen <name>`).
    /// In Release, `screenshotRoute` is always nil and this is unused.
    @ViewBuilder
    func routedScreen(_ route: ScreenRoute) -> some View {
        switch route {
        case .onboarding:
            OnboardingView()
        case .sizeguide:
            NavigationStack { SizeGuideView() }
        case .timeline:
            NavigationStack { TimelineMilestonesView() }
        case .guides:
            NavigationStack { TrimesterGuidesView() }
        case .food:
            NavigationStack { FoodSafetyView() }
        case .kick:
            NavigationStack { KickCounterView() }
        case .contraction:
            NavigationStack { ContractionTimerView() }
        case .log:
            NavigationStack { LogView(embedded: true) }
        case .checklists:
            NavigationStack { ChecklistsView() }
        case .names:
            NavigationStack { BabyNamesView() }
        case .birthplan:
            NavigationStack { BirthPlanView() }
        case .due:
            NavigationStack { DueDateCalculatorView() }
        case .appointments:
            NavigationStack { AppointmentsView() }
        case .questions:
            NavigationStack { DoctorQuestionsView() }
        case .today, .discover, .tools, .community, .more, .settings:
            EmptyView() // tab routes never reach here
        }
    }
}
#endif
