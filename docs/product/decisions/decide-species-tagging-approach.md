---
status: open
type: decision
blocked_by:
  - research-plant-species-identification
---

# Decide: Plant Species Tagging & Identification UX

## Question

Based on [research-plant-species-identification.md](research-plant-species-identification.md), how should v1 identify and store `Species` on a `Planting` or `Snapshot`?

Specifically decide:
1. Primary v1 capture path: manual tagging with autocomplete + free iOS VisionKit Visual Look Up helper, third-party API (e.g., Pl@ntNet), or on-device ML?
2. Multi-species handling for a `Patch` or `Corner` (how a single flower bed links cleanly to multiple `Species` in Room 3).
3. Offline behavior when a user takes a `Snapshot` without cell signal in a backyard or nursery.
