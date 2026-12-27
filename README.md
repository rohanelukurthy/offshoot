# Offshoot

Mobile monorepo built with **Kotlin Multiplatform (KMP)** for shared business logic and **100% native UIs** on both platforms:
- **iOS (`iosApp/`):** Native SwiftUI targeting **iOS 26.0+** (automatic Liquid Glass navigation chrome + custom `.glassEffect` controls), managed declaratively with **XcodeGen** (`iosApp/project.yml`).
- **Android (`androidApp/`):** Native **Jetpack Compose + Material 3** (dynamic color, `minSdk = 28`, `compileSdk = 36`).
- **Shared Core (`shared/`):** Kotlin `2.4.10`, **Ktor** (`3.6.3`), **Room 3** (`3.0.3` + bundled SQLite), **DataStore** (`1.3.0`), shared **`androidx.lifecycle.ViewModel`** (`2.11.1`), **Koin** (`4.2.2`), and **Touchlab SKIE** (`0.10.16`) for idiomatic Swift concurrency and SwiftUI `Observing`.

See [docs/research/mobile-architecture-native-ux.md](docs/research/mobile-architecture-native-ux.md) for the architectural research behind this stack.

---

## Repository Structure

```text
offshoot/
├── shared/          # KMP core: domain, Room 3 DB, DataStore, Ktor client, ViewModels, Koin DI, commonTest
├── androidApp/      # Native Android Jetpack Compose + Material 3 app (com.offshoot.app[.debug])
├── iosApp/          # Native iOS 26 SwiftUI app + XcodeGen project.yml + Debug/Release .xcconfig
├── gradle/          # Central version catalog (libs.versions.toml) & wrapper properties
├── scripts/         # doctor.sh, setup.sh, check.sh
└── .github/         # GitHub Actions CI (Android/shared on Linux, iOS on macOS)
```

---

## Local Setup

### 1. Check your machine toolchain
```bash
./scripts/doctor.sh
```

If any prerequisites are missing on macOS:
1. **JDK 21:** `mise install` (reads `mise.toml`)
2. **XcodeGen & Gradle CLI (optional for wrapper bootstrap):** `brew install xcodegen gradle`
3. **Xcode 26+:** Install from the App Store / Apple Developer, then run:
   ```bash
   sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
   ```
4. **Android Studio & Android SDK (API 36):** `brew install --cask android-studio`, then open Android Studio and install **Android SDK Platform 36** via SDK Manager.

### 2. Initialize the workspace
```bash
./scripts/setup.sh
```
*(If `./gradlew` hasn't been generated yet, run `gradle wrapper --gradle-version 9.1.0` once `gradle` is installed.)*

### 3. Run the apps
- **Android:** Open the repo root in Android Studio and run `androidApp`, or build from CLI:
  ```bash
  ./gradlew :androidApp:assembleDebug
  ```
- **iOS:** Generate the project and open it in Xcode 26+:
  ```bash
  cd iosApp && xcodegen generate && open Offshoot.xcodeproj
  ```
  Select the `Offshoot` scheme and an iOS 26 Simulator, then press **Run** (`⌘R`).

### 4. Run linters & shared unit tests
```bash
./scripts/check.sh
```
