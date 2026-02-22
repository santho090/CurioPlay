# CurioPlay

HomeLab Play MVP scaffold for a parent-first, screen-light activity app.

## Project Contents

- `HomeLabPlay/App`: SwiftUI app entry and tab shell
- `HomeLabPlay/Features`: Multi-step onboarding, Home, Explore, Activity Detail, My List, Profile
- `HomeLabPlay/Models`: Activity schema and product domain models
- `HomeLabPlay/Services`: Local repository, feed/state services, preferences store, analytics logger
- `HomeLabPlay/ViewModels`: Home and Explore view models
- `HomeLabPlay/Data`: Seed activity JSON (30 starter activities) and JSON schema
- `HomeLabPlay/Docs/SETUP.md`: Xcode import and extension steps

## Build

Generate project:

```bash
xcodegen generate
```

Build for simulator:

```bash
xcodebuild -project HomeLabPlay.xcodeproj -scheme HomeLabPlay -destination 'generic/platform=iOS Simulator' build
```
