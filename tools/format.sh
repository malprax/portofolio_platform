#!/usr/bin/env bash

set -euo pipefail

MODE="${1:-write}"

echo "========================================"
echo "     MALPRAX DEVELOPER TOOLKIT"
echo "            DART FORMAT"
echo "========================================"
echo

case "$MODE" in
  check)
    echo "Checking Dart formatting..."
    dart format --output=none --set-exit-if-changed lib test
    ;;
  write)
    echo "Formatting Dart source..."
    dart format lib test
    ;;
  *)
    echo "Usage:"
    echo "  ./tools/format.sh"
    echo "  ./tools/format.sh check"
    exit 1
    ;;
esac

echo
echo "Format process completed."
