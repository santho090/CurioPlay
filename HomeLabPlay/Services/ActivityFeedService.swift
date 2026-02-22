import Foundation

struct ActivityFeedSections {
    let forYou: [Activity]
    let quickFiveMinuteWins: [Activity]
    let noPrep: [Activity]
    let kitchenItems: [Activity]
}

struct ActivityFeedService {
    private let repository: ActivityRepository

    init(repository: ActivityRepository) {
        self.repository = repository
    }

    func loadFeed(preferences: UserPreferences?) throws -> ActivityFeedSections {
        let activities = try repository.fetchAllActivities()
        let personalized = personalize(activities, preferences: preferences)

        return ActivityFeedSections(
            forYou: personalized,
            quickFiveMinuteWins: activities.filter { $0.durationMinutes <= 5 },
            noPrep: activities.filter { $0.prepTimeMinutes <= 5 },
            kitchenItems: activities.filter { activity in
                activity.materials.contains(where: { $0.name.lowercased().contains("vinegar") || $0.name.lowercased().contains("egg") || $0.name.lowercased().contains("cup") || $0.name.lowercased().contains("water") })
            }
        )
    }

    func search(query: String, filter: ActivityFilter) throws -> [Activity] {
        let activities = try repository.fetchAllActivities()
        let normalized = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        return activities.filter { activity in
            let textMatch = normalized.isEmpty
                || activity.title.lowercased().contains(normalized)
                || activity.subCategory.lowercased().contains(normalized)
                || activity.conceptTags.contains(where: { $0.lowercased().contains(normalized) })
                || activity.materials.contains(where: { $0.name.lowercased().contains(normalized) })

            return textMatch && filter.matches(activity)
        }
    }

    private func personalize(_ activities: [Activity], preferences: UserPreferences?) -> [Activity] {
        guard let preferences else {
            return Array(activities.prefix(10))
        }

        let scored = activities.map { activity -> (Activity, Int) in
            var score = 0

            if preferences.interests.contains(activity.category) {
                score += 3
            }

            if let bucket = preferences.timePreference, bucket.contains(activity.durationMinutes) {
                score += 2
            }

            if preferences.ageRanges.contains(where: { range in
                switch range {
                case .twoToFour: return activity.ageMin <= 4 && activity.ageMax >= 2
                case .fiveToSeven: return activity.ageMin <= 7 && activity.ageMax >= 5
                case .eightToTen: return activity.ageMin <= 10 && activity.ageMax >= 8
                case .elevenToThirteen: return activity.ageMin <= 13 && activity.ageMax >= 11
                }
            }) {
                score += 2
            }

            if preferences.materialBuckets.contains(where: { bucket in
                materialBucketMatches(bucket: bucket, activity: activity)
            }) {
                score += 1
            }

            return (activity, score)
        }

        return scored
            .sorted { lhs, rhs in
                if lhs.1 == rhs.1 {
                    return lhs.0.title < rhs.0.title
                }
                return lhs.1 > rhs.1
            }
            .map(\.0)
    }

    private func materialBucketMatches(bucket: MaterialBucket, activity: Activity) -> Bool {
        let materialNames = activity.materials.map { $0.name.lowercased() }
        switch bucket {
        case .kitchen:
            return materialNames.contains(where: { name in
                name.contains("egg") || name.contains("vinegar") || name.contains("cup") || name.contains("spoon")
            })
        case .craftBasics:
            return materialNames.contains(where: { name in
                name.contains("glue") || name.contains("tape") || name.contains("marker") || name.contains("paper")
            })
        case .outdoors:
            return activity.indoorOutdoor == .outdoor || activity.indoorOutdoor == .both
        case .paperOnly:
            return materialNames.allSatisfy { name in
                name.contains("paper") || name.contains("pencil") || name.contains("crayon")
            }
        }
    }
}
