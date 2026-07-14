#!/usr/bin/env bash

set -euo pipefail

BUILD_TYPE="${1:-appbundle}"

echo "========================================"
echo "     MALPRAX DEVELOPER TOOLKIT"
echo "           BUILD ANDROID"
echo "========================================"
echo

case "$BUILD_TYPE" in
  apk)
    flutter build apk --release
    echo
    echo "APK generated in:"
    echo "  build/app/outputs/flutter-apk/"
    ;;
  appbundle|aab)
    flutter build appbundle --release
    echo
    echo "Android App Bundle generated in:"
    echo "  build/app/outputs/bundle/release/"
    ;;
  *)
    echo "Usage:"
    echo "  ./tools/build_android.sh"
    echo "  ./tools/build_android.sh appbundle"
    echo "  ./tools/build_android.sh apk"
    exit 1
    ;;
esac
