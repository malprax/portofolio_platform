#!/usr/bin/env bash

set -euo pipefail

DEVICE_ID="${1:-}"

echo "========================================"
echo "     MALPRAX DEVELOPER TOOLKIT"
echo "              RUN IOS"
echo "========================================"
echo

if [ "$(uname -s)" != "Darwin" ]; then
  echo "iOS development requires macOS."
  exit 1
fi

if [ -n "$DEVICE_ID" ]; then
  flutter run -d "$DEVICE_ID"
  exit 0
fi

echo "Available devices:"
flutter devices
echo
echo "Pass an iPhone or iOS Simulator device ID:"
echo "  ./tools/run_ios.sh <device-id>"
