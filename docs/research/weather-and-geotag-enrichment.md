# Research: Capture Context (Geotag & Weather Enrichment)

**Date:** 2026-12-27  
**Ticket:** [research-weather-and-geotag-enrichment.md](../product/decisions/research-weather-and-geotag-enrichment.md)

## Summary

**Open-Meteo** is the cleanest cross-platform weather source for KMP (callable once from `:shared` Ktor on both iOS and Android, zero API key needed during personal/non-commercial TestFlight development, and identical JSON schema if upgrading to a paid commercial plan later). For iOS 26 reverse geocoding, note that **`CLGeocoder` is deprecated**—use MapKit's **`MKReverseGeocodingRequest`** instead.

---

## Weather API Comparison

| Feature | Open-Meteo | Apple WeatherKit |
| :--- | :--- | :--- |
| **KMP Code Sharing** | **100% shared in `:shared` Ktor** (one HTTP call serves both iOS & Android) | Native Swift SDK on iOS; Android requires signing Apple JWTs and calling REST API |
| **Non-Commercial / Dev Cost** | **Free** (10,000 calls/day, 300k/month, no API key or credit card) | Included with Apple Developer Program ($99/yr): **500,000 calls/month** |
| **Commercial Use** | Requires fixed-price commercial plan (`customer-api.open-meteo.com`, ~1M calls/mo Standard, 99.9% SLA, same API syntax) or self-hosting | Included up to 500k/month; paid monthly tiers for 1M–5M+ calls |
| **Attribution** | Visible CC-BY 4.0 attribution (*"Weather data by Open-Meteo.com"*) on free tier | Strict official Apple Weather branding & legal attribution required |

---

## Location & Reverse Geocoding Findings

1. **iOS 26 Reverse Geocoding (`MKReverseGeocodingRequest`):**
   - Apple deprecated legacy `CoreLocation.CLGeocoder` in favor of MapKit's **`MKReverseGeocodingRequest`** (and `MKGeocodingRequest`). Because Offshoot targets iOS 26.0+, use `MKReverseGeocodingRequest` directly to convert coordinates into a friendly display label (e.g., *"Portland, OR"*) without deprecation debt.
2. **Android Location & Geocoding:**
   - Single-shot location via `FusedLocationProviderClient.getCurrentLocation(Priority.PRIORITY_BALANCED_POWER_ACCURACY, ...)` (coarse/balanced accuracy is plenty for city-level weather and saves battery) + Android `Geocoder` (API 33+ async `getFromLocation` callback).
3. **Senior-Friendly Permission & Privacy Hygiene:**
   - Request **"When In Use"** location only *after* a short, warm explanation (*"Add local temperature & city to your garden snapshots—optional, you can skip anytime"*).
   - Never block taking a `Snapshot` if location is denied or offline; simply leave `locationLabel` and `temperatureC` null and show clean UI without empty dashes.
   - Note that indoor `Pot` snapshots may have less use for outdoor weather than outdoor `Patch`es—storing weather as optional context handles both gracefully.

---

## Primary Sources

- Open-Meteo Documentation, Terms & Pricing: [open-meteo.com/en/docs](https://open-meteo.com/en/docs) & [open-meteo.com/en/pricing](https://open-meteo.com/en/pricing)
- Apple Developer Documentation — WeatherKit & MapKit `MKReverseGeocodingRequest`: [developer.apple.com/documentation/weatherkit](https://developer.apple.com/documentation/weatherkit) & [developer.apple.com/documentation/mapkit](https://developer.apple.com/documentation/mapkit)
