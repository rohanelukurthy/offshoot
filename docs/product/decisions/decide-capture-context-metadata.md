---
status: open
type: decision
blocked_by:
  - research-weather-and-geotag-enrichment
---

# Decide: Capture Context Metadata (Geotag & Weather)

## Question

Based on [research-weather-and-geotag-enrichment.md](research-weather-and-geotag-enrichment.md), which context fields should v1 automatically record on each `Snapshot`, and how should permissions stay gentle for older users?

Specifically decide:
1. Weather provider (e.g., Open-Meteo via shared KMP Ktor vs. Apple WeatherKit) and exact fields stored (temperature, condition code/summary, optional humidity/sunlight).
2. Location privacy & granularity (city/neighborhood display label vs. exact lat/lon, opt-in timing, graceful no-location fallback for indoor `Pot`s).
3. Offline queue behavior: if captured offline, skip weather or backfill weather/location later?
