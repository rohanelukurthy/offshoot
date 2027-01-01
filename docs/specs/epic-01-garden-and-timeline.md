# Epic 01: Quiet Conservatory Theme, My Garden & Growth Timeline

- **Status:** Ready
- **Related Decisions:** [Visual Design System](../product/decisions/decide-visual-design-system.md), [Roadmap](../product/roadmap.md), [GLOSSARY.md](../../GLOSSARY.md)
- **Target Milestone:** TestFlight Build #1 (Internal)

## 1. Goal & User Story

> As a gardener tracking indoor pots and outdoor flower beds, I want to organize my plants into Spaces, capture Snapshots with minimal taps, and browse a calm, legible vertical timeline so I can start documenting growth on my phone right away.

Epic 1 replaces the starter `Items` walking skeleton with the real **Offshoot** product foundation: our **Quiet Conservatory + Botanical Editorial** visual system (with the **Classic Tapered Pot & Tall Vine** monochrome watermark), automatic OS accessibility + **`Comfort View`**, real Room 3 domain persistence, local App Sandbox photo storage, and basic native camera/photo import—without blocking on login, guided camera alignment, species ID, or weather yet.

## 2. Scope

### In Scope
- **Design System & Accessibility:**
  - **Quiet Conservatory** Light & Dark palette, **Botanical Editorial** typography (`New York` / `Newsreader` serif headings & italic species + native sans body), and the **Classic Tapered Pot & Tall Vine** single-shade monochrome watermark (~8–9% opacity) anchored above the bottom bar.
  - Automatic OS accessibility adaptation (Dynamic Type / font scale, Increase Contrast, Bold Text, Reduce Transparency) **plus** an explicit **`Comfort View`** toggle in Settings.
  - Always-labeled 3-tab monochrome bottom bar: **`Garden`** | **`Snap`** | **`Settings`**.
- **Core Domain & Local Storage (`:shared`):**
  - Room 3 entities & DAOs for `Space`, `Planting` (`arrangementStyle`: `Pot` | `Patch` | `Corner`), and `Snapshot` (UUID primary keys, `createdAt`/`updatedAt` timestamps, `isBaseline` flag, optional note).
  - Swappable `PhotoStorage` interface saving originals + thumbnails into App Sandbox (`Documents/snapshots/`), plus an optional **"Also save to Photos"** Settings toggle.
  - Swappable `AnalyticsTracker` interface (wired to a debug/no-op implementation in Epic 1 so events are instrumented from day one).
- **Core Flows (iOS first, then Android mirror):**
  - Create & filter `Space`s (e.g., *Living Room*, *Front Porch*), create/edit/delete `Planting`s (`Pot` / `Patch` / `Corner`), and view a Structured-inspired vertical growth timeline of `Snapshot`s.
  - Capture or import a `Snapshot` via the native camera / photo library (first snapshot automatically becomes the `Baseline`), attach an optional short note, and view full-screen snapshots.

### Non-Goals (Explicitly Out of Scope for Epic 1)
- Guided `Baseline` ghost overlay, tilt brackets, haptics, and MP4 `Timelapse` export *(Epic 2)*.
- Automated `Species` identification (Pl@ntNet / VisionKit) and weather/geotag enrichment *(Epic 3)*.
- Login / Sign in with Apple, cloud backup, and external analytics backend *(next build / Epic 2+)*.

## 3. User Flow & UX States

- **Empty state (`Garden`):** Warm Quiet Conservatory paper with the Pot & Tall Vine watermark and a single clear primary button: *"Add Your First Pot or Patch"*.
- **Empty state (`Planting` Timeline):** Prompt to take or choose the first `Baseline` Snapshot.
- **Loading / saving state:** Non-blocking inline progress indicator while saving/generating thumbnails; never locks navigation.
- **Error / permission-denied state:** If Camera permission is denied, show a calm inline explanation with an *"Open Settings"* button and a fallback *"Choose from Photos"* option.
- **Success / feedback:** Smooth native transitions when adding a Planting or Snapshot; first Snapshot clearly badged as `Baseline`.

### Senior-Friendly & Accessibility Checklist
- [ ] Large tap targets (minimum 44pt iOS / 48dp Android) and always-labeled 3-tab bottom bar
- [ ] Full Dynamic Type / Android font-scale support without text clipping
- [ ] High contrast in Light & Dark modes + crisp solid fallback under *Reduce Transparency* and **`Comfort View`**
- [ ] Plain, warm copy aligned with `GLOSSARY.md` (zero technical jargon)

## 4. Domain & Data Changes

- **Room 3 Schema (`OffshootDatabase` v2 / fresh dev schema):**
  - `spaces`: `id (UUID)`, `name`, `createdAt`, `updatedAt`
  - `plantings`: `id (UUID)`, `spaceId (FK -> spaces.id)`, `name`, `arrangementStyle (POT | PATCH | CORNER)`, `speciesLabel (nullable manual text for now)`, `createdAt`, `updatedAt`
  - `snapshots`: `id (UUID)`, `plantingId (FK -> plantings.id)`, `imagePath (relative sandbox path)`, `thumbnailPath`, `note`, `isBaseline`, `capturedAt`, `createdAt`
- **DataStore Settings:** `comfortViewEnabled: Boolean` (default `false`), `saveToPhotosEnabled: Boolean` (default `false`).
- **Interfaces (`:shared`):**
  - `PhotoStorage` (`save(bytes): StoredPhoto`, `delete(paths)`, `resolvePath(relativePath)`)
  - `AnalyticsTracker` (`track(eventName, properties)`) — initial events: `space_created`, `planting_created`, `snapshot_captured`, `comfort_view_toggled`.

## 5. Platform Split

- **Shared KMP (`:shared`):** Room 3 entities/DAOs, `GardenRepository`, `PhotoStorage` (`expect/actual` sandbox paths), `SettingsRepository` updates, `AnalyticsTracker` (no-op/debug), `GardenViewModel`, `PlantingTimelineViewModel`, `SettingsViewModel`, Koin bindings, and `commonTest` unit tests.
- **iOS (`iosApp/` — SwiftUI, iOS 26 Liquid Glass):** Quiet Conservatory theme tokens, `New York` + `SF Pro` typography, Pot & Tall Vine SwiftUI `Shape`/vector watermark, automatic OS accessibility + `Comfort View`, 3-tab Liquid Glass `TabView` (`Garden` | `Snap` | `Settings`), native camera (`UIImagePickerController` / `PhotosPicker`), optional `PHPhotoLibrary` save copy.
- **Android (`androidApp/` — Jetpack Compose, Material 3):** Quiet Conservatory Material 3 color scheme, bundled `Newsreader` + `Roboto` typography, Pot & Tall Vine Compose `Vector` watermark, `Comfort View` + font-scale support, 3-tab `NavigationBar`, `ActivityResultContracts.TakePicture` / `PickVisualMedia`, optional `MediaStore` save copy.

## 6. Acceptance Criteria & Verification

- [ ] Shared unit tests pass (`./gradlew :shared:iosSimulatorArm64Test` and `:shared:testAndroidHostTest`)
- [ ] Lint passes (`./gradlew ktlintCheck` & `xcrun swift-format lint --strict --configuration .swift-format --recursive iosApp/Sources`)
- [ ] Verified on iOS Simulator / TestFlight device: create a Space, add a Pot & Patch, snap/import 2+ Snapshots, verify persistence across restart, verify Light/Dark + `Comfort View` + Dynamic Type
- [ ] Verified on Android Emulator / device: same end-to-end flow mirrored in native Material 3

## 7. Mobile Concepts Learned in This Epic

- Designing a cross-platform theme system (SwiftUI `Color`/`Font.Design.serif`/Liquid Glass + Compose Material 3) with real OS accessibility (`Dynamic Type`, `Increase Contrast`, `Reduce Transparency`).
- Relational Room 3 schemas with foreign keys and cascading deletes in KMP.
- App Sandbox file storage vs. optional Camera Roll / MediaStore mirroring on iOS and Android.
