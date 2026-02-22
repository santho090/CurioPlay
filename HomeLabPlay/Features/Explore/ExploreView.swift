import SwiftUI

struct ExploreView: View {
    @StateObject private var viewModel = ExploreViewModel()

    var body: some View {
        NavigationStack {
            List {
                filterControls

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }

                Section("Results (\(viewModel.activities.count))") {
                    ForEach(viewModel.activities) { activity in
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
            .listStyle(.plain)
            .navigationTitle("Explore")
            .searchable(text: $viewModel.query, prompt: "egg, counting, rainy day...")
            .onSubmit(of: .search) {
                AnalyticsService.shared.track(
                    .exploreQueryChanged,
                    properties: ["query_length": String(viewModel.query.count)]
                )
                viewModel.refresh()
            }
            .onAppear {
                AnalyticsService.shared.track(.exploreViewed, properties: [:])
                viewModel.refresh()
            }
            .onChange(of: viewModel.query) { _, _ in
                AnalyticsService.shared.track(
                    .exploreQueryChanged,
                    properties: ["query_length": String(viewModel.query.count)]
                )
                viewModel.refresh()
            }
            .onChange(of: viewModel.filter.category) { _, _ in
                viewModel.refresh()
            }
            .onChange(of: viewModel.filter.duration) { _, _ in
                viewModel.refresh()
            }
            .onChange(of: viewModel.filter.messLevel) { _, _ in
                viewModel.refresh()
            }
        }
    }

    private var filterControls: some View {
        Section("Filters") {
            Picker("Category", selection: Binding<ActivityCategory?>(
                get: { viewModel.filter.category },
                set: { viewModel.filter.category = $0 }
            )) {
                Text("Any").tag(nil as ActivityCategory?)
                ForEach(ActivityCategory.allCases, id: \.self) { category in
                    Text(category.title).tag(category as ActivityCategory?)
                }
            }

            Picker("Duration", selection: Binding<DurationBucket?>(
                get: { viewModel.filter.duration },
                set: { viewModel.filter.duration = $0 }
            )) {
                Text("Any").tag(nil as DurationBucket?)
                ForEach(DurationBucket.allCases, id: \.self) { bucket in
                    Text(bucket.rawValue).tag(bucket as DurationBucket?)
                }
            }

            Picker("Mess", selection: Binding<MessLevel?>(
                get: { viewModel.filter.messLevel },
                set: { viewModel.filter.messLevel = $0 }
            )) {
                Text("Any").tag(nil as MessLevel?)
                ForEach(MessLevel.allCases, id: \.self) { mess in
                    Text(mess.rawValue.capitalized).tag(mess as MessLevel?)
                }
            }
        }
    }
}
