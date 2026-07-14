#!/usr/bin/env bash

set -euo pipefail

echo "========================================"
echo "     MALPRAX DEVELOPER TOOLKIT"
echo "             BUILD WEB"
echo "========================================"
echo

flutter build web --release

echo
echo "Web build completed:"
echo "  build/web"
