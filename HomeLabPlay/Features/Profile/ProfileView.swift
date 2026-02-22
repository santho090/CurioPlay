import SwiftUI

struct ProfileView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = true
    @EnvironmentObject private var userPreferencesStore: UserPreferencesStore

    var body: some View {
        NavigationStack {
            Form {
                Section("Preferences") {
                    profileRow(
                        label: "Ages",
                        value: joined(userPreferencesStore.preferences.ageRanges.map(\.title))
                    )
                    profileRow(
                        label: "Interests",
                        value: joined(userPreferencesStore.preferences.interests.map(\.title))
                    )
                    profileRow(
                        label: "Time",
                        value: userPreferencesStore.preferences.timePreference?.rawValue ?? "Not set"
                    )
                    profileRow(
                        label: "Materials",
                        value: joined(userPreferencesStore.preferences.materialBuckets.map(\.title))
                    )
                }

                Section("App") {
                    Button("Reset onboarding") {
                        userPreferencesStore.clear()
                        hasCompletedOnboarding = false
                    }
                    .foregroundStyle(.red)
                }
            }
            .navigationTitle("Profile")
        }
    }

    private func profileRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
        }
    }

    private func joined(_ values: [String]) -> String {
        values.isEmpty ? "Not set" : values.joined(separator: ", ")
    }
}
