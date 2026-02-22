import Foundation

@MainActor
final class HomeViewModel: ObservableObject {
    @Published private(set) var sections: ActivityFeedSections = .init(
        forYou: [],
        quickFiveMinuteWins: [],
        noPrep: [],
        kitchenItems: []
    )
    @Published private(set) var errorMessage: String?

    private let service: ActivityFeedService

    init(service: ActivityFeedService = ActivityFeedService(repository: LocalActivityRepository())) {
        self.service = service
    }

    func load(preferences: UserPreferences?) {
        do {
            sections = try service.loadFeed(preferences: preferences)
            errorMessage = nil
            AnalyticsService.shared.track(
                .feedLoaded,
                properties: [
                    "for_you_count": String(sections.forYou.count),
                    "quick_wins_count": String(sections.quickFiveMinuteWins.count),
                    "has_preferences": String((preferences?.isEmpty == false))
                ]
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
