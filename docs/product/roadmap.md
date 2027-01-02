# Offshoot v1 Product Roadmap

## Destination

Reach an implementation-ready specification for **Offshoot v1**—a warm, senior-friendly, local-first plant and garden timelapse app broken into small, learn-as-you-go epics shippable to TestFlight (iOS-first per epic, then mirrored to Android).

## Design Principles & Standing Notes

- **Senior-Friendly Warmth:** Inspired by [Structured](https://structured.app/)—calm vertical timeline cards, **Botanical Editorial** typography (`New York` / `Newsreader` serif titles + clean native sans body), **Quiet Conservatory** stone-cream/muted-pine/antique-ochre palette with the subtle **Classic Tapered Pot & Tall Vine** monochrome watermark, monochrome 3-tab bar (`Garden` | `Snap` | `Settings`), automatic OS accessibility adaptation (Dynamic Type, Increase Contrast, Reduce Transparency), and an optional **`Comfort View`** toggle.
- **Domain Language:** Follow [GLOSSARY.md](../../GLOSSARY.md) strictly (`Space`, `Planting` [arrangementStyle: `Pot` | `Patch` | `Corner`], `Snapshot`, `Baseline`, `Species`, `Timelapse`).
- **Local-First, Sync-Ready Storage:** App Sandbox is the photo source of truth (no broken links if the Camera Roll changes), with an optional *"Also save copies to Photos"* toggle and native share-sheet export. All primary keys are client-generated UUIDs behind a swappable `PhotoStorage` interface so cloud backup and backend post-processing can plug in cleanly later.
- **Anonymous-First Auth & Swappable Analytics:** Gardeners can capture their first planting immediately with zero login wall, and optionally sign in (including Sign in with Apple for TestFlight/App Store compliance) behind swappable `AuthRepository` and `AnalyticsTracker` interfaces.
- **Native Craft & Learning Cadence:** Build shared logic in `:shared` (KMP) and 100% native UI in SwiftUI (iOS 26 Liquid Glass) and Jetpack Compose (Material 3). Each epic ships iOS first, then mirrors to Android.
- **Spec Rhythm:** Resolve open decisions in `docs/product/decisions/`, then write a focused epic spec using [docs/specs/TEMPLATE.md](../specs/TEMPLATE.md) right before building that epic.

## Decisions So Far

- [Mobile Architecture Research](../research/mobile-architecture-native-ux.md): Use Kotlin Multiplatform (`:shared`) + 100% native SwiftUI (iOS 26 Liquid Glass) and Jetpack Compose (Material 3) in a single monorepo.
- [Domain Glossary](../../GLOSSARY.md): Use `Space` → `Planting` (`Pot` | `Patch` | `Corner`) → `Snapshot`, tagged with `Species`, and `Baseline` / `Timelapse` for camera guidance and playback.
- [Research: Plant Species Identification Options](decisions/research-plant-species-identification.md): Apple VisionKit is UI-only; Pl@ntNet offers 500 free commercial IDs/day via shared KMP Ktor (see [full report](../research/plant-species-identification.md)).
- [Research: On-Device Guided Camera Alignment & Timelapse Export](decisions/research-camera-alignment-and-timelapse.md): Live ghost + CoreMotion/SensorManager + haptics and on-device MP4 export (`AVAssetWriter` / `MediaCodec`) work fully on-device; Vision homography is iOS-only optional polish (see [full report](../research/camera-alignment-and-timelapse.md)).
- [Research: Capture Context (Geotag & Weather/Temperature Enrichment)](decisions/research-weather-and-geotag-enrichment.md): Open-Meteo works cross-platform via KMP Ktor; iOS 26 replaces deprecated `CLGeocoder` with `MKReverseGeocodingRequest` (see [full report](../research/weather-and-geotag-enrichment.md)).
- [Research: Swappable Auth & Analytics Providers for KMP + TestFlight](decisions/research-auth-and-analytics-providers.md): Supabase (`supabase-kt`) + TelemetryDeck/PostHog give clean KMP ergonomics; External TestFlight & App Store require Sign in with Apple (4.8) and in-app Account Deletion (5.1.1(v)) (see [full report](../research/auth-and-analytics-providers.md)).
- [Decide: Visual Design System & Senior-Friendly Aesthetic](decisions/decide-visual-design-system.md): **Quiet Conservatory** palette + **Botanical Editorial** typography (`New York`/`Newsreader` serif titles + native sans body) + **Classic Tapered Pot & Tall Vine** monochrome watermark + monochrome 3-tab bar (`Garden` | `Snap` | `Settings`) + automatic OS accessibility & optional **`Comfort View`** toggle.

## Active Epics

- [Epic 01: Quiet Conservatory Theme, My Garden & Growth Timeline](../specs/epic-01-garden-and-timeline.md) — Ready for TestFlight Build #1 (local-first; login deferred to next build). Tracked in GitHub Issues (`#1`–`#4`).

## Active Decision Queue

Open decision, prototype, and research notes live in [docs/product/decisions/](decisions/). Resolve unblocked items one at a time; once settled, record a one-line gist under **Decisions So Far** above.

## Not Yet Specified (Fog of War)

Areas that are in scope for v1, waiting on earlier decisions to sharpen before ticketing:

- Exact Room 3 database schema & migration plan (depends on settled `Planting`, `Snapshot`, `Species`, weather metadata, and auth state).
- First-launch & gentle permission-priming flow for older users (Camera, Location, optional Photos mirror).
- TestFlight internal/external beta distribution checklist & feedback loop.
- Individual epic specs (`docs/specs/epic-01-*.md` …) — drafted one at a time right before implementation.

## Future Ideas Parking Lot (Out of Scope for v1)

Captured intentionally so nothing gets lost without bloating v1:

- **Cloud Photo Backup & Backend Post-Processing:** Syncing local snapshots to cloud storage (Firebase/Supabase/custom backend) and optional server-side alignment or timelapse rendering at scale.
- **Social Gardens (Beli-Style Following):** Following friends' gardens/spaces, browsing updates from people you know, and discovering inspiring gardens.
- **Birding-Inspired Plant Life-Lists & Difficulty Points:** Collecting species you've successfully grown, with higher points for rarer or harder-to-maintain plants to make gardening playful and rewarding.
- **Greenified Spaces & Architecture Showcases:** Highlighting how people transform indoor rooms, balconies, and yards combining architecture, layout design, and plants.
- **In-App Community Feed:** Publishing timelapses directly to an Offshoot social feed (beyond v1's native share-sheet export to iMessage/Instagram/WhatsApp).
