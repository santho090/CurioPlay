import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @EnvironmentObject private var userPreferencesStore: UserPreferencesStore

    var body: some View {
        NavigationStack {
            List {
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }

                feedSection(title: "For You", activities: viewModel.sections.forYou)
                feedSection(title: "Quick 5-Min Wins", activities: viewModel.sections.quickFiveMinuteWins)
                feedSection(title: "No Prep Activities", activities: viewModel.sections.noPrep)
                feedSection(title: "Using Kitchen Items", activities: viewModel.sections.kitchenItems)
            }
            .listStyle(.plain)
            .navigationTitle("HomeLab Play")
            .refreshable {
                viewModel.load(preferences: userPreferencesStore.preferences)
            }
            .onAppear {
                viewModel.load(preferences: userPreferencesStore.preferences)
            }
        }
    }

    private func feedSection(title: String, activities: [Activity]) -> some View {
        Section(title) {
            ForEach(activities) { activity in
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
