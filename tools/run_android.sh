#!/usr/bin/env bash

set -euo pipefail

DEVICE_ID="${1:-}"

echo "========================================"
echo "     MALPRAX DEVELOPER TOOLKIT"
echo "            RUN ANDROID"
echo "========================================"
echo

if [ -n "$DEVICE_ID" ]; then
  flutter run -d "$DEVICE_ID"
  exit 0
fi

echo "Available devices:"
flutter devices
echo
echo "Pass an Android device ID:"
echo "  ./tools/run_android.sh <device-id>"
echo
echo "Example:"
echo "  ./tools/run_android.sh emulator-5554"
