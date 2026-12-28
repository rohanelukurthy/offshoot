---
status: done
type: research
blocked_by: []
---

# Research: Plant Species Identification Options

## Question

What are the most practical options for identifying plant `Species` (common name + genus/scientific name) from a `Snapshot` on both iOS and Android so results can be saved into our Room 3 schema?

Specifically evaluate against primary sources:
1. **Apple VisionKit Visual Look Up** (`ImageAnalyzer` / `ImageAnalysisInteraction`) — exact limits on programmatic data access.
2. **Third-party Plant ID APIs** (e.g., **Pl@ntNet API**, **Plant.id / Kindwise**, **iNaturalist**) — free tiers, pricing, multi-plant scene handling, terms of use, and ease of calling from KMP Ktor.
3. **On-device ML models** (CoreML / LiteRT / iNaturalist botanical models) — model size, offline feasibility, accuracy, and maintenance burden.

## Resolution

Findings captured in [plant-species-identification.md](../../research/plant-species-identification.md).

- **Apple VisionKit Visual Look Up** is strictly UI-only (opens a system sheet, does not return species strings to app code).
- **Pl@ntNet API** provides **500 free identifications/day** with commercial use allowed and works across both iOS & Android from `:shared` Ktor.
- **Kindwise Plant.id** has only 100 lifetime trial credits before paid packs, while **on-device ML models** add 50–150 MB binary size.

