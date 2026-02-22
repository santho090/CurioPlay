import Foundation

@MainActor
final class ExploreViewModel: ObservableObject {
    @Published var query = ""
    @Published var filter = ActivityFilter()
    @Published private(set) var activities: [Activity] = []
    @Published private(set) var errorMessage: String?

    private let service: ActivityFeedService

    init(service: ActivityFeedService = ActivityFeedService(repository: LocalActivityRepository())) {
        self.service = service
    }

    func refresh() {
        do {
            activities = try service.search(query: query, filter: filter)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
