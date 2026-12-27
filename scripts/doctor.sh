#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

missing=0

ok() { printf "${GREEN}[OK]${NC} %s\n" "$1"; }
warn() { printf "${YELLOW}[WARN]${NC} %s\n" "$1"; }
fail() { printf "${RED}[MISSING]${NC} %s\n" "$1"; missing=$((missing + 1)); }

echo "==> Offshoot Toolchain Doctor"
echo ""

# 1. JDK 21 (prefer mise if installed)
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate bash 2>/dev/null || true)"
fi

if command -v java >/dev/null 2>&1 && java -version >/dev/null 2>&1; then
  java_ver="$(java -version 2>&1 | head -n 1)"
  if echo "$java_ver" | grep -qE '"21\.'; then
    ok "JDK 21 found: $java_ver"
  else
    warn "Java found ($java_ver), expected JDK 21. Run: mise install"
  fi
else
  fail "JDK 21 not found. Install via: mise install"
fi

# 2. Android SDK
android_sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
if [ -d "$android_sdk/platforms" ]; then
  ok "Android SDK found at: $android_sdk"
  if [ -d "$android_sdk/platforms/android-36" ]; then
    ok "Android API 36 platform installed"
  else
    warn "Android API 36 platform not installed yet. Install via Android Studio -> SDK Manager (Android 16 / API 36)."
  fi
else
  fail "Android SDK not found at $android_sdk. Install Android Studio: brew install --cask android-studio (then complete SDK Manager setup)."
fi

# 3. Xcode 26+ (macOS only)
if [ "$(uname -s)" = "Darwin" ]; then
  if xcodebuild -version >/dev/null 2>&1; then
    xcode_ver="$(xcodebuild -version | head -n 1)"
    xcode_major="$(echo "$xcode_ver" | awk '{print $2}' | cut -d. -f1)"
    if [ "${xcode_major:-0}" -ge 26 ]; then
      ok "$xcode_ver"
    else
      warn "$xcode_ver found, but iOS 26 Liquid Glass requires Xcode 26+."
    fi
  else
    fail "Full Xcode is not active (Command Line Tools only). Install Xcode 26+ from the App Store / Apple Developer, then run: sudo xcode-select -s /Applications/Xcode.app/Contents/Developer"
  fi

  # 4. XcodeGen
  if command -v xcodegen >/dev/null 2>&1; then
    ok "xcodegen found: $(xcodegen --version)"
  else
    fail "xcodegen not found. Install via: brew install xcodegen"
  fi

  # 5. swift-format (built into Xcode 16+ / Swift 6+ or via Homebrew)
  if command -v swift-format >/dev/null 2>&1 || xcrun --find swift-format >/dev/null 2>&1; then
    ok "swift-format available"
  else
    warn "swift-format not found. Install via Xcode 26+ or: brew install swift-format"
  fi
fi

echo ""
if [ "$missing" -eq 0 ]; then
  echo "All required tools are present! Run ./scripts/setup.sh to initialize the workspace."
else
  echo "$missing required tool(s) missing. Install the items marked [MISSING] above and re-run ./scripts/doctor.sh."
  exit 1
fi
