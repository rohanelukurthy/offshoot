#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate bash 2>/dev/null || true)"
fi

GRADLE_BIN="./gradlew"
if [ ! -x "$GRADLE_BIN" ]; then
  GRADLE_BIN="gradle"
fi

echo "==> 1. Kotlin formatting & lint (ktlintCheck)"
"$GRADLE_BIN" ktlintCheck

echo "==> 2. Shared KMP unit tests (Android Host JVM)"
"$GRADLE_BIN" :shared:testAndroidHostTest

if [ "$(uname -s)" = "Darwin" ]; then
  echo "==> 3. Swift formatting check (swift-format)"
  if command -v swift-format >/dev/null 2>&1; then
    swift-format lint --strict --configuration .swift-format --recursive iosApp/Sources
  elif xcrun --find swift-format >/dev/null 2>&1; then
    xcrun swift-format lint --strict --configuration .swift-format --recursive iosApp/Sources
  else
    echo "Skipping swift-format (not installed)."
  fi
fi

echo "==> All checks passed!"
