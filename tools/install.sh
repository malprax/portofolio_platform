#!/usr/bin/env bash

set -euo pipefail

PROJECT_NAME=$(basename "$PWD")
IGNORE_FILE="backup.ignore"

echo "========================================"
echo "     MALPRAX DEVELOPER TOOLKIT"
echo "          PROJECT INSTALLER"
echo "========================================"
echo "Project : $PROJECT_NAME"
echo

if [ ! -f "pubspec.yaml" ]; then
  echo "ERROR: pubspec.yaml tidak ditemukan."
  echo "Jalankan script ini dari root project Flutter."
  exit 1
fi

echo "[1/6] Checking Flutter..."

if ! command -v flutter >/dev/null 2>&1; then
  echo "ERROR: Flutter tidak ditemukan di PATH."
  echo "Install Flutter dan pastikan perintah flutter dapat dijalankan."
  exit 1
fi

FLUTTER_VERSION=$(flutter --version | head -n 1)
echo "OK: $FLUTTER_VERSION"

echo
echo "[2/6] Checking Git..."

if command -v git >/dev/null 2>&1; then
  GIT_VERSION=$(git --version)
  echo "OK: $GIT_VERSION"
else
  echo "WARNING: Git tidak ditemukan."
  echo "Project tetap dapat dijalankan, tetapi version control tidak tersedia."
fi

echo
echo "[3/6] Setting toolkit permissions..."

if [ -d "tools" ]; then
  chmod +x tools/*.sh
  echo "OK: tools/*.sh executable"
else
  echo "ERROR: Folder tools tidak ditemukan."
  exit 1
fi

echo
echo "[4/6] Checking backup.ignore..."

if [ ! -f "$IGNORE_FILE" ]; then
  echo "$IGNORE_FILE tidak ditemukan."
  echo "Membuat default $IGNORE_FILE..."

  cat > "$IGNORE_FILE" <<'EOF'
.git/
.dart_tool/
build/
backup/
ios/Pods/
android/.gradle/
node_modules/
.idea/
.vscode/

.env
.env.*

*.jks
*.keystore
*.p12
*.pem
*.key
*.crt
*.mobileprovision

google-services.json
GoogleService-Info.plist
service-account.json
serviceAccountKey.json
firebase_options.dart

secrets/
credentials/
private/
certificates/
keys/

.DS_Store
EOF

  echo "OK: $IGNORE_FILE dibuat"
else
  echo "OK: $IGNORE_FILE tersedia"
fi

echo
echo "[5/6] Installing dependencies..."

flutter pub get

echo
echo "OK: Dependencies installed"

echo
echo "[6/6] Running analyzer..."

flutter analyze

echo
echo "OK: Analyzer completed"

DART_VERSION=$(dart --version 2>&1)
DART_FILES=$(find lib -type f -name "*.dart" | wc -l | tr -d ' ')
PROJECT_SIZE=$(du -sh . | awk '{print $1}')

echo
echo "========================================"
echo " Project Ready"
echo "========================================"
echo "Project    : $PROJECT_NAME"
echo "Flutter    : $FLUTTER_VERSION"
echo "Dart       : $DART_VERSION"
echo "Dart Files : $DART_FILES"
echo "Size       : $PROJECT_SIZE"
echo "========================================"
echo
echo "Useful commands:"
echo "  ./tools/run_web.sh"
echo "  ./tools/analyze.sh"
echo "  ./tools/test.sh"
echo "  ./tools/backup.sh"
echo "  ./tools/release.sh web"