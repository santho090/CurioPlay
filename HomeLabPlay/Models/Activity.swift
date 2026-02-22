import Foundation

struct Activity: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let category: ActivityCategory
    let subCategory: String
    let ageMin: Int
    let ageMax: Int
    let durationMinutes: Int
    let prepTimeMinutes: Int
    let messLevel: MessLevel
    let energyLevel: EnergyLevel
    let indoorOutdoor: IndoorOutdoor
    let materials: [MaterialItem]
    let safetyNotes: [String]
    let learningGoals: [String]
    let conceptTags: [String]
    let steps: [ActivityStep]
    let stepVisuals: [String]?
    let parentExplainer: String?
    let variations: [String]
    let successSignals: [String]
    let troubleshooting: [String]
    let printableSummary: String
    let languageLevel: LanguageLevel
    let featuredImage: String

    let seasonalTags: [String]?
    let groupSize: String?
    let specialNeedsAdaptations: [String]?
    let cleanupTips: [String]?
    let estimatedCost: Double?
    let repeatabilityScore: Int?
}

struct MaterialItem: Codable, Hashable {
    let name: String
    let quantity: String?
    let substitutes: [String]
}

struct ActivityStep: Codable, Hashable, Identifiable {
    let order: Int
    let text: String
    let visual: String?

    var id: Int { order }
}

enum ActivityCategory: String, Codable, CaseIterable {
    case science
    case math
    case games
    case creativity
    case lifeSkills = "life_skills"
    case behaviorSocial = "behavior_social"
    case movement

    var title: String {
        switch self {
        case .science: return "Science"
        case .math: return "Math"
        case .games: return "Games"
        case .creativity: return "Creativity"
        case .lifeSkills: return "Life Skills"
        case .behaviorSocial: return "Behavior/Social"
        case .movement: return "Movement"
        }
    }
}

enum MessLevel: String, Codable, CaseIterable {
    case low
    case medium
    case high
}

enum EnergyLevel: String, Codable, CaseIterable {
    case calm
    case active
    case mixed
}

enum IndoorOutdoor: String, Codable, CaseIterable {
    case indoor
    case outdoor
    case both
}

enum LanguageLevel: String, Codable {
    case parentFacing = "parent_facing"
    case kidFacing = "kid_facing"
}
