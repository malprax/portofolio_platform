#!/usr/bin/env bash

set -euo pipefail

PROJECT_ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$PROJECT_ROOT" || exit 1

SOURCE_SVG="assets/branding/logo.svg"

FAVICON="web/favicon.png"
ICON_192="web/icons/Icon-192.png"
ICON_512="web/icons/Icon-512.png"
MASKABLE_192="web/icons/Icon-maskable-192.png"
MASKABLE_512="web/icons/Icon-maskable-512.png"

echo "========================================"
echo " Build Portfolio Branding"
echo "========================================"

if [ ! -f "$SOURCE_SVG" ]; then
  echo
  echo "ERROR: SVG logo tidak ditemukan:"
  echo "$SOURCE_SVG"
  echo
  echo "Simpan logo utama sebagai:"
  echo "assets/branding/logo.svg"
  exit 1
fi

if command -v inkscape >/dev/null 2>&1; then
  RENDERER="inkscape"
elif command -v magick >/dev/null 2>&1; then
  RENDERER="magick"
else
  echo
  echo "ERROR: Inkscape atau ImageMagick belum tersedia."
  echo
  echo "Install salah satu:"
  echo
  echo "brew install --cask inkscape"
  echo
  echo "atau"
  echo
  echo "brew install imagemagick"
  exit 1
fi

mkdir -p web/icons

echo
echo "Renderer: $RENDERER"

if [ "$RENDERER" = "inkscape" ]; then
  inkscape "$SOURCE_SVG" \
    --export-type=png \
    --export-width=64 \
    --export-height=64 \
    --export-filename="$FAVICON"

  inkscape "$SOURCE_SVG" \
    --export-type=png \
    --export-width=192 \
    --export-height=192 \
    --export-filename="$ICON_192"

  inkscape "$SOURCE_SVG" \
    --export-type=png \
    --export-width=512 \
    --export-height=512 \
    --export-filename="$ICON_512"
else
  magick -background none "$SOURCE_SVG" \
    -resize 64x64 \
    "$FAVICON"

  magick -background none "$SOURCE_SVG" \
    -resize 192x192 \
    "$ICON_192"

  magick -background none "$SOURCE_SVG" \
    -resize 512x512 \
    "$ICON_512"
fi

cp "$ICON_192" "$MASKABLE_192"
cp "$ICON_512" "$MASKABLE_512"

# The source keeps the complete circular mark inside the maskable safe zone.

echo
echo "Generated files:"
ls -lh \
  "$FAVICON" \
  "$ICON_192" \
  "$ICON_512" \
  "$MASKABLE_192" \
  "$MASKABLE_512"

echo
echo "Branding build complete."
