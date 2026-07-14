#!/usr/bin/env bash

set -euo pipefail

MODE="${1:-no-codesign}"

echo "========================================"
echo "     MALPRAX DEVELOPER TOOLKIT"
echo "             BUILD IOS"
echo "========================================"
echo

if [ "$(uname -s)" != "Darwin" ]; then
  echo "iOS builds require macOS."
  exit 1
fi

case "$MODE" in
  no-codesign)
    flutter build ios --release --no-codesign
    ;;
  signed)
    flutter build ios --release
    ;;
  ipa)
    flutter build ipa --release
    ;;
  *)
    echo "Usage:"
    echo "  ./tools/build_ios.sh"
    echo "  ./tools/build_ios.sh no-codesign"
    echo "  ./tools/build_ios.sh signed"
    echo "  ./tools/build_ios.sh ipa"
    exit 1
    ;;
esac

echo
echo "iOS build completed."
