#!/usr/bin/env bash

set -euo pipefail

PROJECT_ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$PROJECT_ROOT"

if [[ ! -f build/web/index.html || ! -f build/web/main.dart.js || ! -f build/web/.htaccess ]]; then
  echo "ERROR: A successful production build with .htaccess is required." >&2
  echo "Run: bash tools/build_production.sh" >&2
  exit 1
fi

mkdir -p releases
timestamp=$(date +%Y%m%d_%H%M%S)
archive="$PROJECT_ROOT/releases/aulia_sabril_academic_portfolio_${timestamp}.zip"

(
  cd build/web
  zip -q -r "$archive" .
)

if [[ ! -s "$archive" ]]; then
  echo "ERROR: Release archive was not created." >&2
  exit 1
fi

if ! unzip -Z1 "$archive" | grep -q '^\.htaccess$'; then
  echo "ERROR: Release archive does not contain .htaccess." >&2
  exit 1
fi

if unzip -Z1 "$archive" | grep -E '(^|/)(\.git|test|lib|tools|\.env|backup)(/|$)'; then
  echo "ERROR: Release archive contains source or private files." >&2
  exit 1
fi

echo "$archive"
