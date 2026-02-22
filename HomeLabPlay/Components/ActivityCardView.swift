import SwiftUI

struct ActivityCardView: View {
    let activity: Activity
    @EnvironmentObject private var userActivityStore: UserActivityStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Text(activity.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Spacer()
                Button {
                    userActivityStore.toggleSaved(activityID: activity.id)
                    AnalyticsService.shared.track(
                        .activitySavedToggled,
                        properties: [
                            "activity_id": activity.id,
                            "is_saved": String(userActivityStore.savedActivityIDs.contains(activity.id))
                        ]
                    )
                } label: {
                    Image(systemName: userActivityStore.savedActivityIDs.contains(activity.id) ? "bookmark.fill" : "bookmark")
                        .foregroundStyle(.blue)
                }
                .buttonStyle(.plain)
            }

            Text("\(activity.category.title) • \(activity.ageMin)-\(activity.ageMax) • \(activity.durationMinutes) min • \(activity.messLevel.rawValue.capitalized) mess")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let firstGoal = activity.learningGoals.first {
                Text("Practice: \(firstGoal)")
                    .font(.subheadline)
                    .foregroundStyle(.primary)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }
}
