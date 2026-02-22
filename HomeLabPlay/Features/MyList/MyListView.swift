import SwiftUI

struct MyListView: View {
    @EnvironmentObject private var userActivityStore: UserActivityStore
    @StateObject private var viewModel = ExploreViewModel()

    var body: some View {
        NavigationStack {
            List {
                Section("Saved (\(savedActivities.count))") {
                    if savedActivities.isEmpty {
                        Text("No saved activities yet.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(savedActivities) { activity in
                            NavigationLink {
                                ActivityDetailView(activity: activity)
                            } label: {
                                ActivityCardView(activity: activity)
                                    .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                            .listRowSeparator(.hidden)
                        }
                    }
                }

                Section("Tried (\(triedActivities.count))") {
                    if triedActivities.isEmpty {
                        Text("No tried activities yet.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(triedActivities) { activity in
                            NavigationLink {
                                ActivityDetailView(activity: activity)
                            } label: {
                                ActivityCardView(activity: activity)
                                    .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                            .listRowSeparator(.hidden)
                        }
                    }
                }

                Section("Loved (\(lovedActivities.count))") {
                    if lovedActivities.isEmpty {
                        Text("No loved activities yet.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(lovedActivities) { activity in
                            NavigationLink {
                                ActivityDetailView(activity: activity)
                            } label: {
                                ActivityCardView(activity: activity)
                                    .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                            .listRowSeparator(.hidden)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("My List")
            .onAppear {
                viewModel.refresh()
                AnalyticsService.shared.track(
                    .myListViewed,
                    properties: [
                        "saved_count": String(userActivityStore.savedActivityIDs.count),
                        "tried_count": String(userActivityStore.triedActivityIDs.count),
                        "loved_count": String(userActivityStore.lovedActivityIDs.count)
                    ]
                )
            }
        }
    }

    private var savedActivities: [Activity] {
        viewModel.activities.filter { userActivityStore.savedActivityIDs.contains($0.id) }
    }

    private var triedActivities: [Activity] {
        viewModel.activities.filter { userActivityStore.triedActivityIDs.contains($0.id) }
    }

    private var lovedActivities: [Activity] {
        viewModel.activities.filter { userActivityStore.lovedActivityIDs.contains($0.id) }
    }
}
