import Foundation

struct UserPreferences: Codable {
    var ageRanges: [AgeRange]
    var interests: [ActivityCategory]
    var timePreference: DurationBucket?
    var materialBuckets: [MaterialBucket]

    static let empty = UserPreferences(
        ageRanges: [],
        interests: [],
        timePreference: nil,
        materialBuckets: []
    )

    var isEmpty: Bool {
        ageRanges.isEmpty
            && interests.isEmpty
            && timePreference == nil
            && materialBuckets.isEmpty
    }
}

enum AgeRange: String, Codable, CaseIterable {
    case twoToFour = "2-4"
    case fiveToSeven = "5-7"
    case eightToTen = "8-10"
    case elevenToThirteen = "11-13"

    var title: String { rawValue }
}

enum MaterialBucket: String, Codable, CaseIterable {
    case kitchen
    case craftBasics = "craft_basics"
    case outdoors
    case paperOnly = "paper_only"

    var title: String {
        switch self {
        case .kitchen: return "Kitchen"
        case .craftBasics: return "Craft basics"
        case .outdoors: return "Outdoors"
        case .paperOnly: return "Paper only"
        }
    }
}
