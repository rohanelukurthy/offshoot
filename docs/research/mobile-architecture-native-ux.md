# Mobile Architecture Research: Native Look & Feel on iOS (Liquid Glass) and Android (Material 3)

**Date:** 2026-12-26  
**Question:** What is the path of least resistance and highest value for building a new app for both iOS and Android where both platforms feel genuinely native—including Apple's **Liquid Glass** on iOS and **Material 3** on Android?

---

## Executive Summary & Recommendation

There is no single "free lunch," because **native look and feel is fundamentally tied to rendering real platform controls** (SwiftUI/UIKit on iOS; Jetpack Compose/Material 3 on Android). Any framework that draws its own pixels onto a canvas (**Flutter** via Impeller, **Compose Multiplatform** via Skia/Skiko) will perpetually chase Apple and Google design changes rather than inheriting them on day one.

Which path gives the **least resistance and highest value** depends primarily on **where your app's complexity lives** and **what language you already move fastest in**:

1. **Best overall for a true native-first app with non-trivial client logic → Kotlin Multiplatform (KMP) + Native UIs (SwiftUI + Jetpack Compose)**
   - **100% native UI on both platforms** (automatic iOS Liquid Glass + full Material 3 Expressive) while sharing networking, local storage, domain models, and ViewModels in Kotlin.
   - Backed officially by JetBrains and Google (Jetpack Room, DataStore, ViewModel, Lifecycle, and Navigation all support KMP), with Kotlin's **Swift Export** now in Beta (Kotlin 2.5.0+).
2. **Lowest resistance if your app is thin-client / backend-driven (or you want to validate on one platform first) → Two Fully Native Apps (SwiftUI + Jetpack Compose)**
   - Zero cross-platform build/interop tax, zero wrapper lag, day-1 OS features.
   - If most business logic lives on a backend behind a typed API contract (OpenAPI / GraphQL / gRPC), KMP's Gradle + Xcode + Kotlin/Native setup can cost *more* effort than duplicating thin client state in Swift and Kotlin.
3. **Lowest resistance for a single codebase (especially if you know TypeScript/React) → Expo / React Native with Native Primitives (`NativeTabs`, `@expo/ui`, `expo-glass-effect`)**
   - Unlike Flutter or Compose Multiplatform, Expo now exposes **real native SwiftUI and Jetpack Compose primitives** (`@expo/ui`, stable as of SDK 56), **native OS tab bars with automatic iOS Liquid Glass** (`expo-router/native-tabs`, stable as of SDK 58), and native `UIVisualEffectView` glass (`expo-glass-effect`).
   - Best velocity for a solo builder in JS/TS, with the trade-off of slightly more friction when pushing cutting-edge platform-specific UI beyond what Expo has wrapped.
4. **Strong wildcard for Swift-first developers → Skip (`skip.dev`)**
   - Write Swift/SwiftUI once: iOS runs 100% unmodified SwiftUI (day-1 Liquid Glass), and Android maps SwiftUI to native Jetpack Compose + Material 3. Now completely free and open source (Apache 2.0 core), though with a smaller ecosystem than KMP or Expo.
5. **Avoid for this specific goal → Flutter and Compose Multiplatform (shared UI)**
   - Both draw custom pixels instead of native controls, creating a permanent fidelity and maintenance gap for iOS Liquid Glass.

---

## Comparison Matrix

| Architecture | iOS Liquid Glass Fidelity | Android Material 3 Fidelity | Shared Code Scope | Tooling & Build Friction | Best Fit |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **KMP + Native UIs** (SwiftUI + Compose) | **Native (Day 1)** | **Native (Day 1)** | Logic, networking, DB, ViewModels (~50–70%) | Medium–High (Xcode + Android Studio + Gradle + Kotlin/Native) | Rich client logic, offline-first, long-term mobile investment |
| **Two Fully Native Apps** (SwiftUI + Compose) | **Native (Day 1)** | **Native (Day 1)** | Backend API contract only (0% client code) | **Low per platform** (standard first-party tooling, 2 repos/projects) | Thin API-driven clients, iOS-first MVP, maximum OS polish |
| **Expo / React Native** (`@expo/ui` + `NativeTabs`) | **High (Native views)** | **High (Native views)** | Almost everything (~85–95%, with platform branches for native UI) | **Low–Medium** (single TS/JS codebase + EAS/Expo tooling) | Solo dev / small team fluent in TS/React wanting 1 codebase |
| **Skip** (SwiftUI → Compose) | **Native (Day 1)** | **High (Native Compose)** | Logic + most UI (~80–90%) | Medium (Xcode + Skip toolchain, smaller ecosystem) | Swift/iOS-first developer who wants a native Android twin |
| **Compose Multiplatform (Shared UI)** | **Low** (Skia-drawn unless wrapped in SwiftUI) | **Native (Day 1)** | Logic + UI (~90%+) | Medium | Brand-uniform apps where platform-native chrome is not required |
| **Flutter** | **Low / Simulated** (Impeller shaders; lags OS) | **Medium–High** (Impeller-drawn M3) | Logic + UI (~95%+) | Low–Medium | Brand-custom UIs prioritizing identical look across platforms |

---

## Primary-Source Findings by Option

### 1. Platform Baselines: What "Truly Native" Requires Today

#### iOS: SwiftUI & Liquid Glass
According to Apple's official documentation (*Adopting Liquid Glass*, *Applying Liquid Glass to custom views*, and *Materials* on [developer.apple.com/documentation](https://developer.apple.com/documentation/)):
- **Automatic adoption:** Standard SwiftUI and UIKit components—navigation bars, tab bars, toolbars, sheets, popovers, alerts, and system controls—automatically adopt Liquid Glass geometry, refraction, scroll-edge effects, and focus/overlap responsiveness simply by compiling against the current Xcode SDK. Custom hardcoded bar backgrounds interfere with these system effects and should be removed.
- **Custom view APIs:** SwiftUI provides first-party APIs for custom chrome:
  - `.glassEffect(_:in:)` (applying `.regular`, `.clear`, `.interactive()`, `.tint(_:)`, etc. to arbitrary shapes)
  - `GlassEffectContainer` (blending and morphing multiple glass elements into a unified surface for visual continuity and rendering performance)
  - `GlassEffectTransition` / `.glassEffectTransition(_:in:)`
  - Built-in button styles (`GlassButtonStyle`, `GlassProminentButtonStyle`) and `.backgroundExtensionEffect()` for edge-to-edge content scrolling behind glass chrome.
- **Design rule:** Apple specifies that Liquid Glass belongs strictly in the **functional control/navigation layer** floating above content—not in the content layer itself—and must degrade gracefully under accessibility settings like *Reduce Transparency*.

#### Android: Jetpack Compose & Material 3 (Expressive)
According to Google's official Android documentation ([Material Design 3 in Compose](https://developer.android.com/develop/ui/compose/designsystems/material3) and [Compose Material 3 Releases](https://developer.android.com/jetpack/androidx/releases/compose-material3)):
- Modern native Android look and feel is anchored in **Jetpack Compose** with `androidx.compose.material3`, covering dynamic color (Material You), updated M3 Expressive typography, shapes, and physics-based motion.

**Takeaway:** Any stack that puts you directly in SwiftUI on iOS and Jetpack Compose on Android gives you Apple and Google's design systems for free—including future OS redesigns after Liquid Glass and Material 3 Expressive.

---

### 2. Kotlin Multiplatform (KMP) + Native UIs (SwiftUI + Jetpack Compose)

#### What Primary Sources Confirm
- **Official Architecture:** Both JetBrains ([Native UI: Shared logic](https://kotlinlang.org/docs/multiplatform/native-ui.html), [Set up iOS integration](https://kotlinlang.org/docs/multiplatform/ios-integration.html)) and Google ([Kotlin Multiplatform on Android Developers](https://developer.android.com/kotlin/multiplatform)) officially endorse sharing business logic, networking (e.g., Ktor), data persistence, and state management in Kotlin while keeping UI 100% native in SwiftUI and Jetpack Compose.
- **Google Jetpack KMP Libraries:** Core Android Jetpack libraries now support KMP targets directly ([developer.android.com/kotlin/multiplatform](https://developer.android.com/kotlin/multiplatform)):
  - **ViewModel & Lifecycle** (`androidx.lifecycle:lifecycle-viewmodel`, `lifecycle-runtime`) for shared UI state/logic in `commonMain`
  - **Room** (`androidx.room3` with KSP and `androidx.sqlite:sqlite-bundled`) for cross-platform SQLite ORM
  - **DataStore** (`androidx.datastore:datastore-preferences-core`) for transactional key-value persistence
  - **Navigation / Navigation Event** components for multiplatform navigation primitives
- **Swift Export (Beta):** Starting with **Kotlin 2.5.0**, JetBrains' [Swift export](https://kotlinlang.org/docs/swift-export.html) reached **Beta**, translating Kotlin directly into idiomatic Swift without the legacy Objective-C header layer:
  - `suspend fun` → Swift `async throws` ([Mappings between Kotlin and Swift](https://kotlinlang.org/docs/swift-export-mappings.html))
  - `Flow<T>` → Swift `AsyncSequence`
  - `sealed` hierarchies → exhaustive Swift `switch` via `.sealedType()`
  - Multi-module support, preserved packages, non-boxed nullable primitives, and [SwiftPM export](https://kotlinlang.org/docs/swift-package-export-setup.html)
  - **Requirements & Limitations** ([Set up Swift export](https://kotlinlang.org/docs/swift-export-set-up.html), [Migrate to Swift export](https://kotlinlang.org/docs/swift-export-migrate.html)): Requires Kotlin 2.5.0+, Gradle 8.14+, Xcode 16+, and minimum deployment target **iOS 18.0+**. Generic type parameters remain restricted (often erased to upper bounds, requiring non-generic API wrappers at the Swift boundary), and CocoaPods is not supported (SwiftPM / direct Xcode integration only). Projects needing older iOS targets or richer Obj-C-bridge helpers still use traditional Obj-C framework export (often paired with Touchlab's SKIE).

#### Value vs. Resistance
- **Highest value when:** The app has meaningful local state—offline support, caching, sync queues, complex domain rules, local DB (Room), or shared ViewModels—where duplicating logic in two languages causes subtle platform drift.
- **Resistance points:** You still write all UI twice (SwiftUI + Compose), maintain two IDEs/ecosystems (Xcode + Android Studio/Gradle), and pay an upfront setup + build-time tax for Kotlin/Native compilation and the Kotlin↔Swift boundary.

---

### 3. Two Fully Native Apps (Swift/SwiftUI + Kotlin/Jetpack Compose)

#### What Primary Sources Confirm
- Direct use of Apple's SwiftUI ([developer.apple.com/documentation](https://developer.apple.com/documentation/)) and Google's Jetpack Compose ([developer.android.com/develop/ui/compose/designsystems/material3](https://developer.android.com/develop/ui/compose/designsystems/material3)) eliminates every cross-platform bridge, transpiler, or build plugin.
- Standard system components automatically adopt iOS Liquid Glass and Android Material 3 Expressive, and OS-specific capabilities (Widgets, Live Activities, App Intents, Share Extensions, WearOS/watchOS) work out of the box with zero wrapper waiting period.

#### Value vs. Resistance
- **Path of least resistance when:**
  - Your app is **API/backend-centric** (most logic lives on your server; clients mainly authenticate, fetch typed JSON/gRPC responses, render native screens, and send mutations). Generating typed Swift and Kotlin clients from a shared OpenAPI or Protobuf schema eliminates the boilerplate that KMP would otherwise share, without taking on KMP's build complexity.
  - You want to **ship iOS first** to validate the product, then build Android once the UX and features settle (so you aren't rewriting both platforms during early iteration).
- **Resistance points:** Every feature—including client-side validation, state machines, caching, and bug fixes—must be implemented and maintained twice.

---

### 4. Expo / React Native with Native UI Primitives

#### What Primary Sources Confirm
React Native's **New Architecture (Fabric)** provides synchronous layout and direct C++ core integration with native host views ([reactnative.dev](https://reactnative.dev/)), which is necessary for real-time glass backdrop sampling and smooth scrolling without legacy bridge jank. On top of Fabric, Expo has shifted aggressively toward **true native UI primitives**:

- **`@expo/ui` (Stable as of Expo SDK 56):** Official Expo documentation ([Universal `@expo/ui`](https://docs.expo.dev/versions/latest/sdk/ui/), [Expo UI & SwiftUI Guide](https://docs.expo.dev/guides/expo-ui-swift-ui/)) exposes real **SwiftUI** components on iOS (`@expo/ui/swift-ui`) and real **Jetpack Compose** components on Android (`@expo/ui/jetpack-compose`), rather than re-implementing them in JS. Includes native modifiers such as `.glassEffect()` on iOS, wrapped inside a `<Host>` container.
- **`NativeTabs` (`expo-router/native-tabs`, Stable as of Expo SDK 58):** Official Expo Router documentation ([Native Tabs Guide](https://docs.expo.dev/router/advanced/native-tabs/), [API Reference](https://docs.expo.dev/versions/latest/sdk/router-native-tabs/)) delegates tab bar rendering directly to the OS's native tab bar—automatically adopting **iOS Liquid Glass**, SF Symbols (`sf`), badges, scroll-to-top, and Android Material conventions (`md`).
  - *Documented constraints:* Every tab screen must be declared explicitly as a `NativeTabs.Trigger`; certain router wrappers (like `Stack.Protected`) cannot wrap triggers directly; heavy JS-driven custom tab bar animations are unsupported because rendering belongs to the OS; web requires a separate fallback layout.
- **`expo-glass-effect` (`GlassView`):** Official Expo module ([GlassEffect SDK Reference](https://docs.expo.dev/versions/latest/sdk/glass-effect/)) rendering native iOS `UIVisualEffectView` glass surfaces on **iOS 26+** (gracefully falling back to a standard `View` elsewhere).
  - *Documented quirk:* Animating or setting `opacity: 0` on a `GlassView` or ancestor breaks the native glass rendering; transitions must use the `glassEffectStyle` `animate` / `animationDuration` props instead.

#### Value vs. Resistance
- **Path of least resistance when:** You are a solo developer or small team already strong in **TypeScript/React** and want **one codebase, one language, fast refresh, and Expo/EAS tooling** while still shipping genuine Liquid Glass chrome and native OS controls.
- **Resistance points:** You still have to respect platform differences if you want both platforms to feel truly native (branching between `@expo/ui/swift-ui` and `@expo/ui/jetpack-compose` for advanced screens), newly announced Apple/Google APIs still require waiting for Expo bindings (or writing a small Expo Module in Swift/Kotlin), and mixing RN views with `<Host>` native trees has layout boundaries to manage.

---

### 5. Skip (`skip.dev`) — Swift/SwiftUI Single Codebase for iOS & Android

#### What Primary Sources Confirm
According to official Skip documentation ([skip.dev](https://skip.dev/)):
- **Native on both ends:** iOS runs **unmodified native Swift and SwiftUI**, so iOS 26 **Liquid Glass works on day one** with zero framework delay. On Android, Skip builds native Kotlin/Jetpack Compose via either **Skip Lite** (Swift-to-Kotlin transpilation) or **Skip Fuse** (native Swift compiled with the official Swift SDK for Android + JNI), using `SkipUI` to map SwiftUI views to **Jetpack Compose + Material 3**.
- **Licensing:** Skip dropped its paid subscription/revenue tiers and is now completely **free and open source** (Apache 2.0 for core components, funded via sponsorships).
- **Limitations:** `SkipUI` covers a large subset of SwiftUI, not 100% of Apple's API surface. Newer iOS-only modifiers (such as custom `GlassEffectContainer` morphing) or Darwin-only frameworks require `#if os(iOS)` / `#if os(Android)` branching or embedding raw Jetpack Compose (`ComposeView`). Smaller community and third-party library ecosystem than KMP or Expo.

#### Value vs. Resistance
- **Highest value when:** You are already a **Swift/SwiftUI developer** (or want iOS to be 100% first-class SwiftUI) and want a native Jetpack Compose Android counterpart without maintaining a full second codebase.

---

### 6. Why Canvas-Rendered Frameworks Fall Short Here

#### Compose Multiplatform (Shared UI on iOS)
- According to JetBrains' official documentation ([kotlinlang.org/docs/multiplatform](https://kotlinlang.org/docs/multiplatform/compose-swiftui-integration.html)), Compose Multiplatform renders iOS UI via **Skia/Skiko** onto a canvas rather than native UIKit/SwiftUI views.
- Default Material components look like Android on iOS. While bi-directional SwiftUI interop (`UIViewControllerRepresentable`) exists, wrapping every navigation bar, sheet, tab bar, and glass control in SwiftUI defeats the point of sharing UI—you end up back at **KMP + Native UIs** with extra glue.

#### Flutter
- Flutter renders all widgets via its **Impeller** engine rather than native UIKit/SwiftUI views.
- Official iOS 26 Liquid Glass support in Cupertino widgets is tracked in [flutter/flutter#170310](https://github.com/flutter/flutter/issues/170310). To move faster, the Flutter team decoupled Material and Cupertino into standalone packages (`material_ui` and `cupertino_ui`) and began implementing Liquid Glass via custom Impeller fragment shaders (e.g., `liquid_glass_render.frag`), alongside separate tracking for system preferences like *Reduce Transparency* (e.g., `#196170`).
- **Bottom line:** Even once complete, Flutter's Liquid Glass is a **shader-based approximation** of Apple's private/system material rather than actual iOS controls. Every future Apple or Google OS design overhaul will repeat this lag cycle.

---

## Decision Guide: How to Choose for Your App

Use this quick filter before writing code:

1. **Do you already know TypeScript/React much better than Swift + Kotlin, and want one repo to move fast?**
   → **Choose Expo (React Native)** using `expo-router/native-tabs`, `expo-glass-effect`, and `@expo/ui` (SwiftUI + Jetpack Compose primitives). You'll hit ~90% native feel at the lowest solo-dev cost.
2. **Are you building a showcase-grade native product with heavy client logic (offline-first, local DB, complex state) and willing to write UI twice?**
   → **Choose KMP + Native UIs (SwiftUI + Jetpack Compose)** with Jetpack KMP libraries (Room, DataStore, ViewModel) and Swift Export (if targeting iOS 18+).
3. **Is your app mostly a thin client talking to a backend API, or do you plan to launch iOS first to validate the idea?**
   → **Choose Two Fully Native Apps (SwiftUI + Jetpack Compose)** sharing a typed API contract (OpenAPI/GraphQL/gRPC). Ship iOS first, then build Android—often lower total friction than maintaining KMP's cross-compilation setup for a thin client.
4. **Are you primarily a Swift developer who wants iOS to be 100% pure SwiftUI and Android to come along for the ride natively?**
   → **Evaluate Skip (`skip.dev`)** on a small 2–3 screen prototype first to verify `SkipUI` covers your Android needs before committing.

---

## Primary Sources

- Apple Developer Documentation — *Adopting Liquid Glass*, *Applying Liquid Glass to custom views*, *Materials*, and SwiftUI `glassEffect(_:in:)` / `GlassEffectContainer`: [developer.apple.com/documentation](https://developer.apple.com/documentation/)
- Google Android Developers — *Material Design 3 in Compose*: [developer.android.com/develop/ui/compose/designsystems/material3](https://developer.android.com/develop/ui/compose/designsystems/material3)
- Google Android Developers — *Compose Material 3 Releases*: [developer.android.com/jetpack/androidx/releases/compose-material3](https://developer.android.com/jetpack/androidx/releases/compose-material3)
- Google Android Developers — *Kotlin Multiplatform Support & Jetpack KMP Libraries*: [developer.android.com/kotlin/multiplatform](https://developer.android.com/kotlin/multiplatform)
- JetBrains Kotlin Documentation — *Native UI: Shared logic*: [kotlinlang.org/docs/multiplatform/native-ui.html](https://kotlinlang.org/docs/multiplatform/native-ui.html)
- JetBrains Kotlin Documentation — *Set up iOS integration*: [kotlinlang.org/docs/multiplatform/ios-integration.html](https://kotlinlang.org/docs/multiplatform/ios-integration.html)
- JetBrains Kotlin Documentation — *Swift Export* (Overview, Setup, Migration, Mappings, SwiftPM):
  - [kotlinlang.org/docs/swift-export.html](https://kotlinlang.org/docs/swift-export.html)
  - [kotlinlang.org/docs/swift-export-set-up.html](https://kotlinlang.org/docs/swift-export-set-up.html)
  - [kotlinlang.org/docs/swift-export-migrate.html](https://kotlinlang.org/docs/swift-export-migrate.html)
  - [kotlinlang.org/docs/swift-export-mappings.html](https://kotlinlang.org/docs/swift-export-mappings.html)
  - [kotlinlang.org/docs/swift-package-export-setup.html](https://kotlinlang.org/docs/swift-package-export-setup.html)
- JetBrains Kotlin Documentation — *Compose Multiplatform & SwiftUI Integration*: [kotlinlang.org/docs/multiplatform/compose-swiftui-integration.html](https://kotlinlang.org/docs/multiplatform/compose-swiftui-integration.html)
- Expo Documentation — *Native Tabs*: [docs.expo.dev/router/advanced/native-tabs/](https://docs.expo.dev/router/advanced/native-tabs/) & [docs.expo.dev/versions/latest/sdk/router-native-tabs/](https://docs.expo.dev/versions/latest/sdk/router-native-tabs/)
- Expo Documentation — *GlassEffect (`expo-glass-effect`)*: [docs.expo.dev/versions/latest/sdk/glass-effect/](https://docs.expo.dev/versions/latest/sdk/glass-effect/)
- Expo Documentation — *Universal `@expo/ui` & SwiftUI Guide*: [docs.expo.dev/versions/latest/sdk/ui/](https://docs.expo.dev/versions/latest/sdk/ui/) & [docs.expo.dev/guides/expo-ui-swift-ui/](https://docs.expo.dev/guides/expo-ui-swift-ui/)
- React Native Documentation — *New Architecture (Fabric)*: [reactnative.dev](https://reactnative.dev/)
- Skip Documentation — *SwiftUI to Jetpack Compose (`SkipUI`, Skip Lite / Skip Fuse, Open Source)*: [skip.dev](https://skip.dev/)
- Flutter GitHub — *Support for iOS 26 "Liquid Glass" Design in Cupertino Widgets*: [github.com/flutter/flutter/issues/170310](https://github.com/flutter/flutter/issues/170310)
