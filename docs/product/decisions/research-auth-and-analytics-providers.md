---
status: done
type: research
blocked_by: []
---

# Research: Swappable Auth & Analytics Providers for KMP + TestFlight

## Question

Which Auth + Analytics stack gives the lowest friction for an **anonymous-first + optional Sign-In** v1 (compatible with TestFlight, Sign in with Apple, and App Store deletion rules) while staying cleanly replaceable behind `:shared` interfaces (`AuthRepository`, `AnalyticsTracker`)?

Compare primary-source options:
1. **Firebase Auth + Firebase Analytics** (via `firebase-kotlin-sdk` / GitLive or native iOS/Android SDKs behind KMP interfaces) — anonymous auth + account linking, Sign in with Apple, free tier, KMP friction.
2. **Supabase Auth** (`supabase-kt` native KMP SDK) + **PostHog** or **TelemetryDeck** — pure KMP support, anonymous sign-in + linking, privacy-friendly analytics, migration portability.
3. **Apple TestFlight & App Store compliance requirements** (Internal vs. External TestFlight review, Sign in with Apple rule, in-app account deletion rule).

## Resolution

Findings captured in [auth-and-analytics-providers.md](../../research/auth-and-analytics-providers.md).

- **Supabase Auth (`supabase-kt`)** has first-party KMP support, built-in `signInAnonymously()`, clean account linking, and native Apple token helpers (avoid web OAuth fallback to skip 6-month `.p8` key rotation).
- **TelemetryDeck** (50k/mo free, cookieless/zero-PII, minimal privacy labels) and **PostHog** (1M/mo free, funnels/flags) fit cleanly behind a `:shared` `AnalyticsTracker` interface with far less privacy overhead than Firebase Analytics.
- **TestFlight / App Store rules:** Internal TestFlight has no review; External TestFlight & App Store enforce **Sign in with Apple (4.8)** whenever third-party login is offered and **in-app Account Deletion (5.1.1(v))** (including Apple token revocation).

