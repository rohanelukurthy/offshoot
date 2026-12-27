#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "==> 1. Configuring repo git hooks (.githooks)"
git config core.hooksPath .githooks

echo "==> 2. Installing pinned runtimes via mise (JDK 21)"
if command -v mise >/dev/null 2>&1; then
  mise install
  eval "$(mise activate bash)"
else
  echo "mise not found; using system Java (ensure JDK 21 is active)."
fi

echo "==> 2. Checking Gradle wrapper"
if [ -x "./gradlew" ]; then
  ./gradlew --version
else
  echo "WARNING: ./gradlew is missing. Run 'gradle wrapper --gradle-version 9.1.0' once Gradle is available."
fi

if [ "$(uname -s)" = "Darwin" ]; then
  echo "==> 3. Generating iosApp/Offshoot.xcodeproj via XcodeGen"
  if command -v xcodegen >/dev/null 2>&1; then
    (cd iosApp && xcodegen generate)
  else
    echo "WARNING: xcodegen not installed. Run: brew install xcodegen && (cd iosApp && xcodegen generate)"
  fi
fi

echo "==> Done! Run ./scripts/doctor.sh to verify your full toolchain."
