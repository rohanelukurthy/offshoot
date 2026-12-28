# Research: Swappable Auth & Analytics Providers for KMP + TestFlight

**Date:** 2026-12-27  
**Ticket:** [research-auth-and-analytics-providers.md](../product/decisions/research-auth-and-analytics-providers.md)

## Summary

For an **anonymous-first + optional Sign-In** KMP app shipping to TestFlight (with a clean exit path to a custom backend later), **Supabase Auth (`supabase-kt`)** has noticeably cleaner KMP ergonomics than Firebase (native KMP SDK, built-in `signInAnonymously()` + Postgres RLS + native Sign in with Apple helpers). For analytics behind a thin `:shared` `AnalyticsTracker` interface, **TelemetryDeck** (privacy-first, zero PII, minimal Apple Privacy Nutrition Labels) or **PostHog** (1M free events/mo + funnels/feature flags) beat Firebase Analytics on privacy simplicity.

---

## 1. Auth Providers for KMP

| Dimension | Supabase Auth (`supabase-kt`) | Firebase Auth (`gitlive-firebase-kotlin-sdk`) |
| :--- | :--- | :--- |
| **KMP Native Support** | **First-party KMP SDK** (`auth-kt` on Ktor—zero native wrapper ceremony) | Community wrapper (`gitlive`) bridging native Firebase iOS/Android SDKs |
| **Anonymous Sign-In** | Built-in `supabase.auth.signInAnonymously()` creating a real Postgres `auth.users` row (`is_anonymous = true`) | Built-in `auth.signInAnonymously()` |
| **Upgrade / Link Account** | `supabase.auth.updateUser()` / identity linking from shared code | `user.link(with: credential)` (requires handling iOS Apple credential-merge edge cases) |
| **Sign in with Apple** | Native iOS integration supported; **avoid** web OAuth fallback where Apple requires 6-month `.p8` secret key rotation | Requires custom `expect/actual` Swift `ASAuthorizationAppleIDProvider` bridge + nonce handling |
| **Backend Portability** | Standard PostgreSQL + JWTs; easy to wrap behind `:shared` `AuthRepository` and swap later | Proprietary Firebase UID/SDK; also swappable behind `AuthRepository`, heavier SDK footprint |

---

## 2. Analytics Providers (Behind `:shared` `AnalyticsTracker`)

| Dimension | TelemetryDeck | PostHog | Firebase Analytics |
| :--- | :--- | :--- | :--- |
| **Free Tier** | **50,000 events / month** (3 apps, 3-month retention) | **1,000,000 events / month** (1–2 yr retention, no credit card) | **Unlimited free** (up to 500 distinct event names) |
| **Privacy & Compliance** | **Cookieless, no PII/IPs**, rotating salted ID, EU-hosted — minimal App Store privacy labels & no consent banners | Tracks user journeys & optional session replay; supports EU hosting & IP masking | Deep device/advertising identifiers (IDFA/ATT & GDPR CMP overhead if ads enabled) |
| **KMP Integration** | Thin `AnalyticsTracker` calling native Swift/Android SDKs or Ktor REST ingest | Thin `AnalyticsTracker` calling native iOS/Android PostHog SDKs | Thin `AnalyticsTracker` wrapping native Firebase SDKs |
| **Best Fit for Offshoot** | **Indie/trust-first:** Clean feature & funnel metrics for older users without intrusive tracking | **Product-growth suite:** Funnels, feature flags, and large free volume | Best only if already all-in on Firebase + Google Ads/BigQuery |

---

## 3. Apple TestFlight & App Store Compliance Rules (Critical to Know Early)

1. **TestFlight Internal vs. External Beta:**
   - **Internal Testing** (up to 100 App Store Connect team members, e.g., yourself): **No Apple Beta Review** required.
   - **External Testing** (friends, family, beta gardeners via link, up to 10,000 testers): Requires **Beta App Review** on the first build of each version.
2. **Guideline 4.8 — Sign in with Apple:**
   - If you offer **any** third-party login (Google, etc.), you **must** offer **Sign in with Apple** prominently alongside it (and respect Apple's Hide My Email relay). Offering Sign in with Apple + Email (or Sign in with Apple + Google) keeps you compliant on day one.
3. **Guideline 5.1.1(v) — In-App Account Deletion:**
   - Any app supporting account creation **must** provide an in-app **Delete Account** button inside Settings/Account that actually deletes user data (not just deactivating)—and for Sign in with Apple accounts, revokes the Apple refresh token via `https://appleid.apple.com/auth/revoke`. Missing this is one of the top reasons External TestFlight and App Store submissions get rejected.

---

## Primary Sources

- Supabase Documentation — Anonymous Sign-Ins & Kotlin SDK (`supabase-kt`): [supabase.com/docs/guides/auth/auth-anonymous](https://supabase.com/docs/guides/auth/auth-anonymous)
- Firebase Documentation — Anonymous Auth & Account Linking: [firebase.google.com/docs/auth](https://firebase.google.com/docs/auth)
- TelemetryDeck Pricing & Privacy: [telemetrydeck.com](https://telemetrydeck.com/)
- PostHog Pricing & Mobile SDKs: [posthog.com/pricing](https://posthog.com/pricing)
- Apple Developer — TestFlight & App Store Review Guidelines (4.8 & 5.1.1(v)): [developer.apple.com/testflight](https://developer.apple.com/testflight/) & [developer.apple.com/app-store/review/guidelines](https://developer.apple.com/app-store/review/guidelines/)
