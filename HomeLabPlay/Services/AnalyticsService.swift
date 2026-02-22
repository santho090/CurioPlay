import Foundation
import OSLog

enum AnalyticsEvent: String {
    case onboardingCompleted = "onboarding_completed"
    case onboardingSkipped = "onboarding_skipped"
    case feedLoaded = "feed_loaded"
    case exploreViewed = "explore_viewed"
    case exploreQueryChanged = "explore_query_changed"
    case activityOpened = "activity_opened"
    case activitySavedToggled = "activity_saved_toggled"
    case activityMarkedTried = "activity_marked_tried"
    case feedbackSubmitted = "feedback_submitted"
    case myListViewed = "my_list_viewed"
}

protocol AnalyticsTracking {
    func track(_ event: AnalyticsEvent, properties: [String: String])
}

final class AnalyticsService: AnalyticsTracking {
    static let shared = AnalyticsService()

    private let logger = Logger(subsystem: "com.curioplay.homelabplay", category: "analytics")

    private init() {}

    func track(_ event: AnalyticsEvent, properties: [String: String] = [:]) {
        let payload = properties
            .sorted { $0.key < $1.key }
            .map { "\($0.key)=\($0.value)" }
            .joined(separator: ",")
        logger.info("event=\(event.rawValue, privacy: .public) props=\(payload, privacy: .public)")
    }
}
