import SwiftUI

struct OnboardingView: View {
    enum Step: Int, CaseIterable {
        case welcome
        case ages
        case interests
        case time
        case materials
    }

    let onComplete: () -> Void
    let onSkip: () -> Void

    @EnvironmentObject private var userPreferencesStore: UserPreferencesStore
    @State private var step: Step = .welcome
    @State private var selectedAges: Set<AgeRange> = []
    @State private var selectedInterests: Set<ActivityCategory> = []
    @State private var selectedTime: DurationBucket?
    @State private var selectedMaterials: Set<MaterialBucket> = []

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                progressHeader
                content
                Spacer()
                actions
            }
            .padding(24)
            .navigationTitle("Quick Setup")
        }
    }

    private var progressHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            if step != .welcome {
                Text("Step \(step.rawValue) of \(Step.allCases.count - 1)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                ProgressView(value: Double(step.rawValue), total: Double(Step.allCases.count - 1))
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .welcome:
            VStack(alignment: .leading, spacing: 16) {
                Text("HomeLab Play")
                    .font(.largeTitle.bold())
                Text("Fun, hands-on learning with things you already have.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                Label("Find activities in under 30 seconds", systemImage: "clock")
                Label("Use everyday household materials", systemImage: "house")
                Label("Keep screens light and play active", systemImage: "heart")
            }
        case .ages:
            selectionList(
                title: "How old is your child?",
                subtitle: "Choose one or more.",
                values: AgeRange.allCases,
                isSelected: { selectedAges.contains($0) },
                label: { $0.title },
                onToggle: { age in
                    toggle(age, in: &selectedAges)
                }
            )
        case .interests:
            selectionList(
                title: "What do you want more of?",
                subtitle: "Pick a few interests.",
                values: ActivityCategory.allCases,
                isSelected: { selectedInterests.contains($0) },
                label: { $0.title },
                onToggle: { category in
                    toggle(category, in: &selectedInterests)
                }
            )
        case .time:
            VStack(alignment: .leading, spacing: 14) {
                Text("How much time do you usually have?")
                    .font(.title3.bold())
                Text("Pick one. You can change this later.")
                    .foregroundStyle(.secondary)

                ForEach(DurationBucket.allCases, id: \.self) { bucket in
                    Button {
                        selectedTime = selectedTime == bucket ? nil : bucket
                    } label: {
                        HStack {
                            Image(systemName: selectedTime == bucket ? "largecircle.fill.circle" : "circle")
                            Text(bucket.rawValue)
                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        case .materials:
            selectionList(
                title: "What materials do you mostly have?",
                subtitle: "Optional. Helps personalize your feed.",
                values: MaterialBucket.allCases,
                isSelected: { selectedMaterials.contains($0) },
                label: { $0.title },
                onToggle: { material in
                    toggle(material, in: &selectedMaterials)
                }
            )
        }
    }

    private var actions: some View {
        VStack(spacing: 10) {
            Button(primaryTitle) {
                handlePrimaryAction()
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)

            HStack {
                if step != .welcome {
                    Button("Back") {
                        moveBack()
                    }
                }
                Spacer()
                Button("Skip for now") {
                    AnalyticsService.shared.track(.onboardingSkipped, properties: [:])
                    onSkip()
                }
            }
        }
    }

    private var primaryTitle: String {
        step == .materials ? "See Activities" : "Next"
    }

    private func handlePrimaryAction() {
        if step == .materials {
            let preferences = UserPreferences(
                ageRanges: Array(selectedAges).sorted { $0.rawValue < $1.rawValue },
                interests: Array(selectedInterests).sorted { $0.rawValue < $1.rawValue },
                timePreference: selectedTime,
                materialBuckets: Array(selectedMaterials).sorted { $0.rawValue < $1.rawValue }
            )
            userPreferencesStore.save(preferences)
            AnalyticsService.shared.track(
                .onboardingCompleted,
                properties: [
                    "ages_count": String(preferences.ageRanges.count),
                    "interests_count": String(preferences.interests.count),
                    "has_time_preference": String(preferences.timePreference != nil),
                    "materials_count": String(preferences.materialBuckets.count)
                ]
            )
            onComplete()
            return
        }

        if let next = Step(rawValue: step.rawValue + 1) {
            step = next
        }
    }

    private func moveBack() {
        guard let previous = Step(rawValue: step.rawValue - 1) else { return }
        step = previous
    }

    private func toggle<T: Hashable>(_ value: T, in set: inout Set<T>) {
        if set.contains(value) {
            set.remove(value)
        } else {
            set.insert(value)
        }
    }

    private func selectionList<Value: Hashable>(
        title: String,
        subtitle: String,
        values: [Value],
        isSelected: @escaping (Value) -> Bool,
        label: @escaping (Value) -> String,
        onToggle: @escaping (Value) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.title3.bold())
            Text(subtitle)
                .foregroundStyle(.secondary)

            ForEach(values, id: \.self) { value in
                Button {
                    onToggle(value)
                } label: {
                    HStack {
                        Image(systemName: isSelected(value) ? "checkmark.circle.fill" : "circle")
                        Text(label(value))
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
}
