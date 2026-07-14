#!/usr/bin/env bash

set -euo pipefail

PROJECT_NAME=$(basename "$PWD")
STATUS="ready"
WARNINGS=0

echo "========================================"
echo "      MALPRAX PROJECT DOCTOR"
echo "========================================"
echo "Project : $PROJECT_NAME"
echo

if [ ! -f "pubspec.yaml" ]; then
  echo "ERROR: pubspec.yaml tidak ditemukan."
  echo "Jalankan script ini dari root project Flutter."
  exit 1
fi

echo "[1/8] Checking Flutter..."

if ! command -v flutter >/dev/null 2>&1; then
  echo "ERROR: Flutter tidak ditemukan di PATH."
  exit 1
fi

FLUTTER_VERSION=$(flutter --version | head -n 1)
echo "OK: $FLUTTER_VERSION"

echo
echo "[2/8] Checking Dart..."

if ! command -v dart >/dev/null 2>&1; then
  echo "ERROR: Dart tidak ditemukan di PATH."
  exit 1
fi

DART_VERSION=$(dart --version 2>&1)
echo "OK: $DART_VERSION"

echo
echo "[3/8] Checking Git..."

if command -v git >/dev/null 2>&1; then
  GIT_VERSION=$(git --version)
  echo "OK: $GIT_VERSION"
else
  echo "WARNING: Git tidak ditemukan."
  STATUS="warning"
  WARNINGS=$((WARNINGS + 1))
fi

echo
echo "[4/8] Running Flutter Doctor..."

flutter doctor -v

echo
echo "[5/8] Checking project structure..."

REQUIRED_PATHS=(
  "lib"
  "lib/main.dart"
  "pubspec.yaml"
  "tools"
)

for path in "${REQUIRED_PATHS[@]}"; do
  if [ -e "$path" ]; then
    echo "OK: $path"
  else
    echo "MISSING: $path"
    STATUS="warning"
    WARNINGS=$((WARNINGS + 1))
  fi
done

echo
echo "[6/8] Checking dependency state..."

if [ -f "pubspec.lock" ]; then
  echo "OK: pubspec.lock tersedia"
else
  echo "WARNING: pubspec.lock belum tersedia"
  STATUS="warning"
  WARNINGS=$((WARNINGS + 1))
fi

if [ -d ".dart_tool" ]; then
  echo "OK: .dart_tool tersedia"
else
  echo "WARNING: .dart_tool belum tersedia"
  echo "Jalankan: ./tools/pub_get.sh"
  STATUS="warning"
  WARNINGS=$((WARNINGS + 1))
fi

echo
echo "[7/8] Checking toolkit files..."

TOOL_FILES=(
  "backup.sh"
  "install.sh"
  "clean_project.sh"
  "doctor.sh"
  "pub_get.sh"
  "analyze.sh"
  "format.sh"
  "test.sh"
  "run_web.sh"
  "run_android.sh"
  "run_ios.sh"
  "build_web.sh"
  "build_android.sh"
  "build_ios.sh"
  "release.sh"
)

for tool in "${TOOL_FILES[@]}"; do
  if [ -f "tools/$tool" ]; then
    if [ -x "tools/$tool" ]; then
      echo "OK: tools/$tool"
    else
      echo "WARNING: tools/$tool belum executable"
      STATUS="warning"
      WARNINGS=$((WARNINGS + 1))
    fi
  else
    echo "MISSING: tools/$tool"
    STATUS="warning"
    WARNINGS=$((WARNINGS + 1))
  fi
done

echo
echo "[8/8] Collecting project information..."

DART_FILES=$(find lib -type f -name "*.dart" | wc -l | tr -d ' ')
DART_LINES=$(find lib -type f -name "*.dart" -print0 \
  | xargs -0 cat 2>/dev/null \
  | wc -l \
  | tr -d ' ')

TEST_FILES=0

if [ -d "test" ]; then
  TEST_FILES=$(find test -type f -name "*_test.dart" | wc -l | tr -d ' ')
fi

PROJECT_SIZE=$(du -sh . | awk '{print $1}')

echo
echo "========================================"
echo " Doctor Summary"
echo "========================================"
echo "Project      : $PROJECT_NAME"
echo "Flutter      : $FLUTTER_VERSION"
echo "Dart         : $DART_VERSION"
echo "Dart Files   : $DART_FILES"
echo "Dart Lines   : $DART_LINES"
echo "Test Files   : $TEST_FILES"
echo "Project Size : $PROJECT_SIZE"
echo "Warnings     : $WARNINGS"
echo "Status       : $STATUS"
echo "========================================"

if [ "$STATUS" = "ready" ]; then
  echo
  echo "Project environment is ready."
else
  echo
  echo "Doctor selesai dengan peringatan."
  echo "Periksa item WARNING dan MISSING di atas."
fi