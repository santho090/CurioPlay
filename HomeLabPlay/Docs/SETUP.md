# HomeLab Play Scaffold Setup

This repository contains a SwiftUI MVP scaffold that you can import into an Xcode iOS app project.

## What is included

- App shell: onboarding gate + 4-tab navigation.
- Feature screens: Home, Explore, Activity Detail, My List, Profile.
- Onboarding: multi-step setup for ages, interests, time preference, and material availability.
- Data layer: activity models, filters, repository protocol, local JSON repository.
- State: saved/tried/loved persistence via `UserDefaults`.
- Preference persistence: `UserPreferencesStore` saves onboarding choices locally.
- Analytics: lightweight event logging via `AnalyticsService` (OSLog).
- Content seed: `Data/activities.seed.json` (30 starter activities).
- Content contract: `Data/activities.schema.json`.

## Import into Xcode

1. Create a new iOS App project in Xcode named `HomeLabPlay`.
2. Use SwiftUI and Swift language.
3. Copy the `HomeLabPlay/` folder contents into the Xcode project navigator.
4. Ensure `activities.seed.json` is included in the app target's "Copy Bundle Resources".
5. Set `HomeLabPlayApp.swift` as the app entry point.

## MVP extension checklist

- Expand `activities.seed.json` from 30 to 100 activities.
- Expand onboarding with stronger validation and inline recommendation previews.
- Replace mock profile placeholders with editable preferences.
- Persist feedback records (`ActivityFeedback`) in local storage/backend.
- Route analytics events to your backend provider (Amplitude/Mixpanel/Firebase) instead of local logs.
