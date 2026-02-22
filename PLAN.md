# CurioPlay — Implementation Plan

## What We're Building

A parent-first **iPhone app** that works like a "recipe app for learning-through-play." Parents browse/filter 100 curated hands-on learning activities, get step-by-step instructions using household items, save favorites, and log what they've tried. Screen-light by design — the app is a launcher that gets parents into the activity and out of the way.

---

## Tech Stack Decision

| Layer | Choice | Reason |
|---|---|---|
| Framework | **React Native + Expo (SDK 52)** | Native iPhone app, buildable on Linux, publishable to App Store; Expo Go for instant testing on device |
| Language | TypeScript | Type safety on activity data schema |
| Navigation | Expo Router (file-based) | Native tab + stack navigation; mirrors SwiftUI NavigationStack feel |
| Styling | NativeWind (Tailwind for RN) | Consistent design tokens without StyleSheet verbosity |
| UI Kit | React Native Paper (selected components) | Bottom sheets, chips, checkboxes — native feel |
| Icons | @expo/vector-icons (Ionicons) | Full icon set, no extra bundle cost |
| Data | Local JSON (activities catalog) | No backend needed for MVP; CMS migration later |
| State | React Context + AsyncStorage | Preferences, saved/tried — no auth required for MVP |
| Fonts | Inter via expo-font | Clean, readable on iPhone |

> **Why not SwiftUI?** SwiftUI requires macOS + Xcode to compile. React Native + Expo produces a true native iPhone app, testable immediately via Expo Go on any iPhone, and publishable to the App Store — all from our Linux environment.

---

## Directory Structure

```
/home/user/CurioPlay/
├── app/                          # Expo Router file-based routing
│   ├── _layout.tsx               # Root layout (fonts, providers)
│   ├── (tabs)/
│   │   ├── _layout.tsx           # Bottom tab bar (Home/Explore/My List/Profile)
│   │   ├── index.tsx             # Home Feed
│   │   ├── explore.tsx           # Explore + Filters
│   │   ├── my-list.tsx           # Portfolio (Saved/Tried/Loved)
│   │   └── profile.tsx           # Preferences + settings
│   └── activity/
│       └── [id].tsx              # Activity Detail (stack screen)
├── components/
│   ├── onboarding/
│   │   ├── OnboardingFlow.tsx    # Multi-step wrapper
│   │   ├── AgeStep.tsx
│   │   ├── InterestStep.tsx
│   │   └── TimeStep.tsx
│   ├── feed/
│   │   ├── ActivityCard.tsx      # Card used in feed + explore
│   │   ├── FeedSection.tsx       # Labeled horizontal scroll section
│   │   ├── QuickChips.tsx        # Filter chips row
│   │   └── SearchBar.tsx
│   ├── activity/
│   │   ├── MaterialsChecklist.tsx
│   │   ├── StepsList.tsx
│   │   ├── LearningSummary.tsx
│   │   ├── ParentExplainer.tsx   # Collapsible "explain more"
│   │   ├── Variations.tsx
│   │   └── ActionBar.tsx         # Sticky Save + Mark Tried bar
│   ├── filters/
│   │   ├── FilterSheet.tsx       # Bottom sheet filter panel
│   │   └── FilterChip.tsx
│   ├── mylist/
│   │   ├── ListTabs.tsx
│   │   └── TriedActivityRow.tsx
│   └── feedback/
│       └── FeedbackSheet.tsx     # Post-activity bottom sheet
├── data/
│   └── activities.json           # All 100 activities
├── hooks/
│   ├── useUserPreferences.ts     # Age, interests, time pref (AsyncStorage)
│   ├── useActivityState.ts       # Saved/Tried/Loved per activity (AsyncStorage)
│   └── useFilters.ts             # Active filter state + filtered results
├── lib/
│   ├── activities.ts             # Filter/search/sort helpers
│   └── storage.ts                # AsyncStorage wrappers
├── types/
│   └── activity.ts               # Full TypeScript schema
├── assets/
│   └── icons/                    # Category SVG/PNG icons
├── app.json                      # Expo config
├── package.json
└── tsconfig.json
```

---

## TypeScript Data Schema (`types/activity.ts`)

```typescript
export type Category =
  | 'science'
  | 'math'
  | 'creative'
  | 'life-skills'
  | 'social-emotional'
  | 'movement'

export type MessLevel = 'low' | 'medium' | 'high'
export type EnergyLevel = 'calm' | 'active' | 'mixed'
export type IndoorOutdoor = 'indoor' | 'outdoor' | 'both'

export interface Material {
  name: string
  quantity?: string
  substitutes?: string[]
}

export interface Step {
  order: number
  instruction: string
  visual?: string      // asset path
}

export interface Variation {
  label: 'Easier' | 'Harder' | 'Alternate'
  description: string
}

export interface Activity {
  id: string
  title: string
  category: Category
  sub_category: string
  age_min: number
  age_max: number
  duration_minutes: number
  prep_time_minutes: number
  mess_level: MessLevel
  energy_level: EnergyLevel
  indoor_outdoor: IndoorOutdoor
  materials: Material[]
  safety_notes: string[]
  learning_goals: string[]
  concept_tags: string[]
  steps: Step[]
  parent_explainer?: string
  variations: Variation[]
  success_signals: string[]
  troubleshooting: { problem: string; fix: string }[]
  featured_image?: string
  seasonal_tags?: string[]
  group_size?: '1' | '2+'
  cleanup_tips?: string
  estimated_cost?: 'free' | 'under-$5' | 'under-$10'
}

// User state per activity
export interface ActivityUserState {
  saved: boolean
  tried: boolean
  loved: boolean
  dateTried?: string
  note?: string
  childReaction?: 'loved' | 'okay' | 'didnt-like'
  feedback?: FeedbackResult
}

export type FeedbackResult =
  | 'loved-it'
  | 'it-was-okay'
  | 'too-hard'
  | 'child-lost-interest'
  | 'didnt-have-materials'
```

---

## Implementation Phases

### Phase 1 — Foundation (Steps 1–5)
1. **Expo scaffold** — `npx create-expo-app@latest CurioPlay --template blank-typescript`
2. **Dependencies** — Install Expo Router, NativeWind, AsyncStorage, React Native Paper, vector-icons
3. **Types** — `types/activity.ts` (full schema above)
4. **Storage helpers** — `lib/storage.ts` (AsyncStorage get/set wrappers)
5. **Activity query lib** — `lib/activities.ts` (filter by age/category/duration/search)

### Phase 2 — Navigation Shell (Steps 6–8)
6. **Root layout** — `app/_layout.tsx` — font loading, context providers
7. **Bottom tab bar** — `app/(tabs)/_layout.tsx` — Home / Explore / My List / Profile tabs with Ionicons
8. **Onboarding flow** — 4-step modal (Age → Interests → Time → Done), skippable, saved to AsyncStorage; only shown on first launch

### Phase 3 — Activity Data (Step 9)
9. **Seed JSON** — `data/activities.json` with all 100 activities (full schema, 6 categories):
   - Science: 30 activities
   - Math: 20 activities
   - Creative: 15 activities
   - Life Skills: 15 activities
   - Social-Emotional: 10 activities
   - Movement: 10 activities

### Phase 4 — Home Feed (Steps 10–13)
10. **ActivityCard** — Native card (title, category color tag, duration, age, mess level, save icon)
11. **FeedSection** — Horizontal `FlatList` with section header ("For You", "Quick 5-Min", "No Prep")
12. **QuickChips** — Horizontal `ScrollView` of pressable filter chips
13. **Home screen** — `app/(tabs)/index.tsx` — assembles search bar, chips, feed sections personalized by stored preferences

### Phase 5 — Explore + Filters (Steps 14–16)
14. **useFilters hook** — Multi-select filter state + derived filtered activity list
15. **FilterSheet** — `BottomSheet` with all filter dimensions (age, category, duration, mess, energy, indoor/outdoor, group size)
16. **Explore screen** — `app/(tabs)/explore.tsx` — search bar + filter chips + `FlatList` results

### Phase 6 — Activity Detail (Steps 17–23)
17. **MaterialsChecklist** — Checkable `FlatList` of materials (native checkbox feel)
18. **StepsList** — Numbered steps with optional image placeholder
19. **LearningSummary** — Learning goals display
20. **ParentExplainer** — Animated collapsible "Want to explain more?" section
21. **Variations** — Easier/Harder/Alternate rows
22. **ActionBar** — Sticky bottom area: Save (bookmark) + Mark Tried (checkmark) buttons
23. **Activity detail screen** — `app/activity/[id].tsx` — full scroll with all sections, stack navigation header

### Phase 7 — User State + My List (Steps 24–27)
24. **useUserPreferences hook** — Read/write age, interests, time preference via AsyncStorage
25. **useActivityState hook** — Per-activity saved/tried/loved/feedback, persisted via AsyncStorage
26. **ListTabs + TriedActivityRow** — Tab selector (Saved/Tried/Loved) + row with date, child reaction, note
27. **My List screen** — `app/(tabs)/my-list.tsx` — tabbed portfolio view

### Phase 8 — Feedback + Profile (Steps 28–30)
28. **FeedbackSheet** — Bottom sheet after "Mark Tried": radio options (Loved it / Too hard / etc.) + "want similar?" + submit; result stored in activity state
29. **Profile screen** — `app/(tabs)/profile.tsx` — edit age range, interests, time; clear all data option
30. **Recommendation scoring** — Rules-based: boost activities matching preferences + liked categories; demote categories with "too hard" / "didn't have materials" feedback

### Phase 9 — Polish (Steps 31–33)
31. **Category icons** — 6 icons (science flask, numbers, paintbrush, house, heart, lightning bolt) in Ionicons
32. **Empty states** — Empty saved list, no filter results, first-launch state
33. **iPhone polish** — Safe area insets, haptic feedback on save/tried, large tap targets (≥ 44pt), Dynamic Type support

---

## Key Design Decisions

| Decision | Choice | Rationale |
|---|---|---|
| Framework | React Native + Expo | Native iPhone feel, Linux-compatible build, App Store publishable |
| Navigation | Expo Router (file-based) | File-based routing like Next.js; native tab + stack nav |
| State | AsyncStorage + hooks | No auth, no backend; simple, private, offline |
| Content | Static JSON in bundle | Instant offline reads; upgrade to remote CMS in Phase 2 |
| Styling | NativeWind | Tailwind classes work in RN; consistent design tokens |
| Filter UX | Multi-select bottom sheet | Native iOS bottom sheet pattern; non-blocking |
| No accounts | AsyncStorage only | Privacy-first per BRD NFRs; reduces onboarding friction |

---

## Files to Create (in order)

1. `npx create-expo-app` scaffold
2. `types/activity.ts`
3. `data/activities.json` (100 activities)
4. `lib/storage.ts`
5. `lib/activities.ts`
6. `app/_layout.tsx`
7. `app/(tabs)/_layout.tsx`
8. `components/onboarding/OnboardingFlow.tsx` + 3 step files
9. `hooks/useUserPreferences.ts`
10. `hooks/useActivityState.ts`
11. `hooks/useFilters.ts`
12. `components/feed/ActivityCard.tsx`
13. `components/feed/FeedSection.tsx`
14. `components/feed/QuickChips.tsx`
15. `components/feed/SearchBar.tsx`
16. `app/(tabs)/index.tsx`
17. `components/filters/FilterSheet.tsx` + FilterChip
18. `app/(tabs)/explore.tsx`
19. `components/activity/MaterialsChecklist.tsx`
20. `components/activity/StepsList.tsx`
21. `components/activity/LearningSummary.tsx`
22. `components/activity/ParentExplainer.tsx`
23. `components/activity/Variations.tsx`
24. `components/activity/ActionBar.tsx`
25. `app/activity/[id].tsx`
26. `components/mylist/ListTabs.tsx`
27. `components/mylist/TriedActivityRow.tsx`
28. `app/(tabs)/my-list.tsx`
29. `components/feedback/FeedbackSheet.tsx`
30. `app/(tabs)/profile.tsx`

---

## Success Criteria (from BRD)

- [ ] Parent can reach first activity in < 60 seconds from app launch
- [ ] Save / Mark Tried persists across app restarts (AsyncStorage)
- [ ] All 100 activities browsable and searchable offline
- [ ] Onboarding completable in < 8 taps, skippable
- [ ] Post-activity feedback captured and wired to recommendation scoring
- [ ] Safe area insets, tap targets ≥ 44pt, Dynamic Type support
- [ ] App runs on iPhone via Expo Go for immediate testing
