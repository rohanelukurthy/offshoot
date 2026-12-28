---
status: done
type: research
blocked_by: []
---

# Research: Capture Context (Geotag & Weather/Temperature Enrichment)

## Question

What is the cleanest, lowest-friction way to attach optional location (rough area/city name + coordinates) and local temperature/weather conditions to a `Snapshot` across both iOS and Android?

Compare primary-source options:
1. **Open-Meteo API** (free for non-commercial, commercial tiers, no API key needed, callable once from KMP Ktor on both platforms) vs. **Apple WeatherKit** (iOS-native, paid Developer membership quota, attribution requirements, Android gap).
2. **Native reverse geocoding & location APIs** (`CoreLocation` / `MapKit` on iOS 26, `FusedLocationProviderClient` / `Geocoder` on Android) — battery impact, single-shot location requests, and graceful behavior when location permission is denied.

## Resolution

Findings captured in [weather-and-geotag-enrichment.md](../../research/weather-and-geotag-enrichment.md).

- **Open-Meteo** is callable once from `:shared` Ktor across iOS & Android (10k calls/day free non-commercial with CC-BY attribution; identical API schema on paid commercial tiers).
- **Apple WeatherKit** offers 500k calls/month with Apple Developer membership, requires strict Apple Weather branding, and needs JWT REST setup on Android.
- On **iOS 26+**, `CLGeocoder` is deprecated—use MapKit's **`MKReverseGeocodingRequest`** for reverse geocoding.

