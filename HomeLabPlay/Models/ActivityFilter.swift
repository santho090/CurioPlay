import Foundation

struct ActivityFilter {
    var age: Int?
    var category: ActivityCategory?
    var duration: DurationBucket?
    var messLevel: MessLevel?
    var energyLevel: EnergyLevel?
    var indoorOutdoor: IndoorOutdoor?
    var keywords: [String] = []

    func matches(_ activity: Activity) -> Bool {
        let ageMatch = age.map { $0 >= activity.ageMin && $0 <= activity.ageMax } ?? true
        let categoryMatch = category.map { activity.category == $0 } ?? true
        let durationMatch = duration.map { $0.contains(activity.durationMinutes) } ?? true
        let messMatch = messLevel.map { activity.messLevel == $0 } ?? true
        let energyMatch = energyLevel.map { activity.energyLevel == $0 } ?? true
        let indoorOutdoorMatch = indoorOutdoor.map { requested in
            activity.indoorOutdoor == requested || activity.indoorOutdoor == .both || requested == .both
        } ?? true
        let keywordMatch = keywords.isEmpty || keywords.allSatisfy { keyword in
            let normalized = keyword.lowercased()
            return activity.title.lowercased().contains(normalized)
                || activity.subCategory.lowercased().contains(normalized)
                || activity.materials.contains(where: { $0.name.lowercased().contains(normalized) })
                || activity.learningGoals.contains(where: { $0.lowercased().contains(normalized) })
                || activity.conceptTags.contains(where: { $0.lowercased().contains(normalized) })
        }

        return ageMatch
            && categoryMatch
            && durationMatch
            && messMatch
            && energyMatch
            && indoorOutdoorMatch
            && keywordMatch
    }
}

enum DurationBucket: String, CaseIterable, Codable {
    case fiveToTen = "5-10 min"
    case tenToTwenty = "10-20 min"
    case twentyPlus = "20+ min"

    func contains(_ minutes: Int) -> Bool {
        switch self {
        case .fiveToTen: return (5...10).contains(minutes)
        case .tenToTwenty: return (11...20).contains(minutes)
        case .twentyPlus: return minutes > 20
        }
    }
}
