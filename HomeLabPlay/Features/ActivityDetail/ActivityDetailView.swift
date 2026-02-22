import SwiftUI

struct ActivityDetailView: View {
    let activity: Activity
    @EnvironmentObject private var userActivityStore: UserActivityStore
    @State private var showFeedback = false
    @State private var selectedOutcome: FeedbackOutcome = .lovedIt
    @State private var wantsSimilarIdeas = true

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(activity.title)
                        .font(.title2.bold())
                    Text("\(activity.category.title) • Age \(activity.ageMin)-\(activity.ageMax) • \(activity.durationMinutes) min")
                        .foregroundStyle(.secondary)
                    Text("\(activity.prepTimeMinutes) min prep • \(activity.messLevel.rawValue.capitalized) mess • \(activity.indoorOutdoor.rawValue.capitalized)")
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 6)
            }

            Section("What you'll need") {
                ForEach(activity.materials, id: \.name) { material in
                    Text(material.quantity.map { "\($0) \(material.name)" } ?? material.name)
                }
            }

            Section("Before you start") {
                ForEach(activity.safetyNotes, id: \.self) { note in
                    Text("• \(note)")
                }
            }

            Section("Steps") {
                ForEach(activity.steps) { step in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(step.order). \(step.text)")
                        if let visual = step.visual {
                            Text("Visual: \(visual)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Section("What your child learns") {
                ForEach(activity.learningGoals, id: \.self) { goal in
                    Text("• \(goal)")
                }
            }

            if let parentExplainer = activity.parentExplainer {
                Section("Want to explain more?") {
                    Text(parentExplainer)
                }
            }

            Section("Variations") {
                ForEach(activity.variations, id: \.self) { variation in
                    Text("• \(variation)")
                }
            }

            Section("Troubleshooting") {
                ForEach(activity.troubleshooting, id: \.self) { issue in
                    Text("• \(issue)")
                }
            }

            Section {
                Button(userActivityStore.savedActivityIDs.contains(activity.id) ? "Remove from Saved" : "Save Activity") {
                    userActivityStore.toggleSaved(activityID: activity.id)
                    AnalyticsService.shared.track(
                        .activitySavedToggled,
                        properties: [
                            "activity_id": activity.id,
                            "is_saved": String(userActivityStore.savedActivityIDs.contains(activity.id))
                        ]
                    )
                }

                Button("Mark Tried") {
                    userActivityStore.markTried(activityID: activity.id, loved: false)
                    AnalyticsService.shared.track(
                        .activityMarkedTried,
                        properties: ["activity_id": activity.id]
                    )
                    showFeedback = true
                }
            }
        }
        .navigationTitle("Activity")
        .onAppear {
            AnalyticsService.shared.track(
                .activityOpened,
                properties: ["activity_id": activity.id]
            )
        }
        .sheet(isPresented: $showFeedback) {
            NavigationStack {
                Form {
                    Picker("How did it go?", selection: $selectedOutcome) {
                        ForEach(FeedbackOutcome.allCases, id: \.self) { outcome in
                            Text(outcome.title).tag(outcome)
                        }
                    }

                    Toggle("Would you like similar ideas?", isOn: $wantsSimilarIdeas)
                }
                .navigationTitle("Feedback")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Submit") {
                            AnalyticsService.shared.track(
                                .feedbackSubmitted,
                                properties: [
                                    "activity_id": activity.id,
                                    "outcome": selectedOutcome.rawValue,
                                    "wants_similar": String(wantsSimilarIdeas)
                                ]
                            )
                            if selectedOutcome == .lovedIt {
                                userActivityStore.markTried(activityID: activity.id, loved: true)
                            }
                            showFeedback = false
                        }
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }
}
