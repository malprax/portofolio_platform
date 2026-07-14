#!/usr/bin/env bash

set -euo pipefail

TARGET="${1:-web}"

echo "========================================"
echo "     MALPRAX DEVELOPER TOOLKIT"
echo "           RELEASE PIPELINE"
echo "========================================"
echo "Target: $TARGET"
echo

echo "[1/5] Installing dependencies..."
flutter pub get

echo
echo "[2/5] Checking formatting..."
dart format --output=none --set-exit-if-changed lib test

echo
echo "[3/5] Running analyzer..."
flutter analyze

echo
echo "[4/5] Running tests..."
flutter test

echo
echo "[5/5] Building release..."

case "$TARGET" in
  web)
    flutter build web --release
    ;;
  android|appbundle|aab)
    flutter build appbundle --release
    ;;
  apk)
    flutter build apk --release
    ;;
  ios)
    if [ "$(uname -s)" != "Darwin" ]; then
      echo "iOS builds require macOS."
      exit 1
    fi
    flutter build ios --release --no-codesign
    ;;
  all)
    flutter build web --release
    flutter build appbundle --release

    if [ "$(uname -s)" = "Darwin" ]; then
      flutter build ios --release --no-codesign
    else
      echo "Skipping iOS build because the current OS is not macOS."
    fi
    ;;
  *)
    echo "Unknown release target: $TARGET"
    echo
    echo "Available targets:"
    echo "  web"
    echo "  android"
    echo "  apk"
    echo "  ios"
    echo "  all"
    exit 1
    ;;
esac

echo
echo "========================================"
echo " Release completed successfully"
echo "========================================"
