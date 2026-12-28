# Research: Plant Species Identification Options

**Date:** 2026-12-27  
**Ticket:** [research-plant-species-identification.md](../product/decisions/research-plant-species-identification.md)

## Summary

If Offshoot needs programmatic `Species` data (common name + scientific/genus name) stored in Room 3 across both iOS and Android, **Apple's VisionKit Visual Look Up cannot supply it directly** (it is strictly UI-only). For v1, the highest-value, lowest-cost cross-platform path is **Pl@ntNet API** (free up to 500 IDs/day, commercial use allowed, called once from `:shared` Ktor) paired with **manual offline tagging** and an optional **free iOS VisionKit Visual Look Up** tap-to-inspect sheet.

---

## Option Comparison

| Option | Programmatic Schema Data? | Works on iOS & Android? | Offline? | Cost & Commercial Terms | Trade-offs |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Apple VisionKit Visual Look Up** (`ImageAnalyzer` / `ImageAnalysisInteraction`) | **No** (system modal sheet only) | iOS only | Partially (uses Siri Knowledge) | Free (built into iOS) | Great free UX bonus on iOS, but cannot populate Room `Species` rows. |
| **Pl@ntNet API** | **Yes** (JSON: scientific name, genus, family, common names, confidence score) | **Yes** (single KMP Ktor call) | No (queue/retry when online) | **Free: 500 IDs/day** (resets daily UTC), **commercial use allowed**. Paid above 500/day: €1,000/yr base (200k IDs) + €0.005–€0.002/ID. | Best v1 economics; handles single plants well, multi-plant flower beds may need crop-to-plant UX. |
| **Kindwise (Plant.id API)** | **Yes** (taxonomy + optional `plant.health` disease diagnosis) | **Yes** (single KMP Ktor call) | No | **100 free lifetime trial credits** only; paid bundles start at €50 (1,000 credits @ €0.05 down to €0.01/credit; large packs expire in 3 months). | No ongoing free tier; strong later option if plant health/disease diagnostics become a feature. |
| **On-Device ML (CoreML / LiteRT)** | **Yes** | Requires separate model packaging per platform | **Yes** | Free runtime | Large app binary (+50–150 MB for broad botanical taxonomy), lower accuracy than server models, ongoing model updates. |

---

## Key Technical Findings

1. **Apple VisionKit (`ImageAnalyzer` + `ImageAnalysisInteraction`):**
   - Apple's VisionKit detects plants/flowers in third-party image views and displays Apple's interactive Visual Look Up badge, opening a system sheet sourced from Siri Knowledge.
   - However, VisionKit is sandboxed to its system presentation layer and **does not expose raw plant taxonomy strings** to third-party app code.
2. **Pl@ntNet API vs. Kindwise Plant.id:**
   - **Pl@ntNet** explicitly allows commercial apps on its **500 calls/day free tier** with no credit card or contract (one free account per person/org; attribution optional on free tier).
   - **Kindwise Plant.id** uses prepaid credit packs (100 trial credits lifetime, then €0.05/credit minimum €50) and adds plant disease/health assessment endpoints.
3. **Multi-Plant `Patch` / `Corner` Implication:**
   - Whole flower beds contain multiple species in one wide shot. Allowing a gardener to either tap/crop a specific plant when requesting an ID (or attach multiple `Species` tags to one `Planting`) prevents wide-angle shots from confusing plant-ID classifiers.

---

## Primary Sources

- Apple Developer Documentation — VisionKit `ImageAnalyzer` & `ImageAnalysisInteraction`: [developer.apple.com/documentation/visionkit](https://developer.apple.com/documentation/visionkit)
- Pl@ntNet API Documentation & Pricing/Quotas: [my.plantnet.org](https://my.plantnet.org/)
- Kindwise Plant.id API Documentation & Pricing: [kindwise.com/plant-id](https://www.kindwise.com/plant-id)
