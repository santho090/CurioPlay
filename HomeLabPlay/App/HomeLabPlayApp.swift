import SwiftUI

@main
struct HomeLabPlayApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @StateObject private var userActivityStore = UserActivityStore()
    @StateObject private var userPreferencesStore = UserPreferencesStore()

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                RootTabView()
                    .environmentObject(userActivityStore)
                    .environmentObject(userPreferencesStore)
            } else {
                OnboardingView(
                    onComplete: {
                        hasCompletedOnboarding = true
                    },
                    onSkip: {
                        hasCompletedOnboarding = true
                    }
                )
                .environmentObject(userPreferencesStore)
            }
        }
    }
}
