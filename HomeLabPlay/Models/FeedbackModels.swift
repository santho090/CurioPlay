import Foundation

struct ActivityFeedback: Codable, Identifiable {
    let id: UUID
    let activityID: String
    let outcome: FeedbackOutcome
    let wantsSimilarIdeas: Bool
    let date: Date

    init(
        id: UUID = UUID(),
        activityID: String,
        outcome: FeedbackOutcome,
        wantsSimilarIdeas: Bool,
        date: Date = Date()
    ) {
        self.id = id
        self.activityID = activityID
        self.outcome = outcome
        self.wantsSimilarIdeas = wantsSimilarIdeas
        self.date = date
    }
}

enum FeedbackOutcome: String, Codable, CaseIterable {
    case lovedIt = "loved_it"
    case okay = "okay"
    case tooHard = "too_hard"
    case childLostInterest = "child_lost_interest"
    case missingMaterials = "missing_materials"

    var title: String {
        switch self {
        case .lovedIt: return "Loved it"
        case .okay: return "It was okay"
        case .tooHard: return "Too hard"
        case .childLostInterest: return "Child lost interest"
        case .missingMaterials: return "Didn't have materials"
        }
    }
}
