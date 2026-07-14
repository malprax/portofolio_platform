#!/usr/bin/env bash

set -euo pipefail

PROJECT_NAME=$(basename "$PWD")

echo "========================================"
echo "      MALPRAX CLEAN PROJECT"
echo "========================================"
echo "Project : $PROJECT_NAME"
echo

if [ ! -f "pubspec.yaml" ]; then
  echo "ERROR: pubspec.yaml tidak ditemukan."
  echo "Jalankan script ini dari root project."
  exit 1
fi

echo "[1/5] flutter clean..."
flutter clean

echo
echo "[2/5] Removing .dart_tool..."
rm -rf .dart_tool

echo
echo "[3/5] Removing build..."
rm -rf build

echo
echo "[4/5] Installing dependencies..."
flutter pub get

echo
echo "[5/5] Running analyzer..."
flutter analyze

echo
echo "========================================"
echo " Clean Completed"
echo "========================================"
echo "Project : $PROJECT_NAME"
echo "Status  : Ready"
echo "========================================"