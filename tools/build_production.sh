#!/usr/bin/env bash

set -euo pipefail

PROJECT_ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$PROJECT_ROOT"

DOMAIN="https://auliasabril.com"

echo "[1/10] Validating project JSON"
python3 tools/validate_project_json.py

echo "[2/10] Validating academic JSON"
python3 tools/validate_academic_json.py

echo "[3/10] Verifying Dart formatting"
dart format --output=none --set-exit-if-changed lib test

echo "[4/10] Running Flutter analyzer"
flutter analyze

echo "[5/10] Running Flutter tests"
flutter test

echo "[6/10] Cleaning previous build"
flutter clean

echo "[7/10] Resolving dependencies"
flutter pub get

echo "[8/10] Building production web release"
flutter build web --release --dart-define=SITE_BASE_URL="$DOMAIN"

echo "[9/10] Installing Apache SPA configuration"
cp deployment/apache/.htaccess build/web/.htaccess

echo "[10/10] Verifying deployment output"
required_files=(
  index.html
  main.dart.js
  flutter_bootstrap.js
  favicon.png
  manifest.json
  robots.txt
  sitemap.xml
  .htaccess
  icons/Icon-192.png
  icons/Icon-512.png
  icons/Icon-maskable-192.png
  icons/Icon-maskable-512.png
)

for relative_path in "${required_files[@]}"; do
  if [[ ! -s "build/web/$relative_path" ]]; then
    echo "ERROR: Missing or empty production file: build/web/$relative_path" >&2
    exit 1
  fi
done

for forbidden in 'malprax\.com' 'yourdomain\.com' 'example\.com' 'A new Flutter project'; do
  if grep -R -I -n -E "$forbidden" build/web; then
    echo "ERROR: Forbidden production text found: $forbidden" >&2
    exit 1
  fi
done

if grep -I -n -E 'portofolio_platform' build/web/index.html build/web/manifest.json; then
  echo "ERROR: Internal repository name appears in public browser metadata." >&2
  exit 1
fi

if ! grep -q "$DOMAIN" build/web/index.html || \
   ! grep -q "$DOMAIN/sitemap.xml" build/web/robots.txt; then
  echo "ERROR: Production domain metadata is incomplete." >&2
  exit 1
fi

echo "Production build ready at build/web"
