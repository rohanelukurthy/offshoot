---
status: open
type: decision
blocked_by:
  - research-auth-and-analytics-providers
---

# Decide: Swappable Auth & Analytics Contract for v1 + TestFlight

## Question

Based on [research-auth-and-analytics-providers.md](research-auth-and-analytics-providers.md), which Auth and Analytics providers should back our swappable `:shared` interfaces (`AuthRepository`, `AnalyticsTracker`) in v1?

Specifically decide:
1. Auth provider (Supabase Auth via `supabase-kt` vs. Firebase Auth) supporting anonymous-first usage + optional account linking (Sign in with Apple + Google/Email) and an in-app Delete Account path.
2. Analytics provider (PostHog vs. TelemetryDeck vs. Firebase Analytics) + minimal v1 event taxonomy (e.g., `planting_created`, `snapshot_captured`, `alignment_locked`, `timelapse_exported`).
3. Clean abstraction boundary so either provider can be replaced without touching UI or domain models.
