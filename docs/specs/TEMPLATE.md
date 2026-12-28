# Epic NN: <Short Imperative Title>

- **Status:** Draft | Ready | Shipped
- **Related Decisions:** [Link to relevant notes in `docs/product/decisions/`]
- **Target Milestone:** TestFlight Build #N

## 1. Goal & User Story

> As a <persona>, I want to <action> so that <outcome>.

One short paragraph explaining why this epic matters now and what user-visible value it delivers end-to-end.

## 2. Scope

### In Scope
- Bullet list of concrete behaviors delivered in this epic.

### Non-Goals (Explicitly Out of Scope)
- Bullet list of adjacent features intentionally deferred so this epic stays small.

## 3. User Flow & UX States

Describe the screens, navigation, and every UI state:
- **Empty state:**
- **Loading / in-progress state:**
- **Error / offline / permission-denied state:**
- **Success / interaction feedback (animations, haptics):**

### Senior-Friendly & Accessibility Checklist
- [ ] Large tap targets (minimum 44pt iOS / 48dp Android) and uncluttered layout
- [ ] Full Dynamic Type / font-scale support without clipping
- [ ] High contrast in Light & Dark modes (earthy palette) + legible with *Reduce Transparency* enabled
- [ ] Plain, warm copy aligned with `GLOSSARY.md` (zero technical jargon)

## 4. Domain & Data Changes

- **Entities / Room 3 Schema:** (Tables, columns, migrations; UUID keys)
- **Local Storage / Interfaces:** (File paths, `PhotoStorage` / `AuthRepository` / etc.)
- **Analytics Events:** (Event names + properties fired through `AnalyticsTracker`)

## 5. Platform Split

- **Shared KMP (`:shared`):** Domain logic, repositories, Ktor/Room/DataStore, `ViewModel`s, Koin bindings, `commonTest` unit tests.
- **iOS (`iosApp/` — SwiftUI, Liquid Glass):** Native screens, system APIs (`AVFoundation`, `CoreMotion`, `CoreHaptics`, etc.).
- **Android (`androidApp/` — Jetpack Compose, Material 3):** Native screens, system APIs (`CameraX`, `SensorManager`, etc.).

## 6. Acceptance Criteria & Verification

- [ ] Shared unit tests pass (`./gradlew :shared:iosSimulatorArm64Test` / `:shared:testAndroidHostTest`)
- [ ] Lint passes (`./gradlew ktlintCheck` & `swift-format lint --strict`)
- [ ] Verified on iOS Simulator / TestFlight device: <concrete scenario>
- [ ] Verified on Android Emulator / device: <concrete scenario>

## 7. Mobile Concepts Learned in This Epic

- Short bullet list of the native iOS / Android / KMP concepts practiced while building this slice.
