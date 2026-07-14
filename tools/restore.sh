#!/usr/bin/env bash

set -euo pipefail

BACKUP_DIR="backup"

echo "======================================"
echo " Malprax Developer Toolkit - Restore"
echo "======================================"
echo

if [ ! -d "$BACKUP_DIR" ]; then
    echo "ERROR: Folder backup tidak ditemukan."
    exit 1
fi

MANIFEST=$(ls -t "$BACKUP_DIR"/manifest_*.json 2>/dev/null | head -n1)

if [ -z "${MANIFEST:-}" ]; then
    echo "ERROR: Manifest backup tidak ditemukan."
    exit 1
fi

DATE=$(basename "$MANIFEST")
DATE=${DATE#manifest_}
DATE=${DATE%.json}

SOURCE="$BACKUP_DIR/source_$DATE.txt"
STRUCTURE="$BACKUP_DIR/structure_$DATE.txt"
PUBSPEC="$BACKUP_DIR/pubspec_$DATE.yaml"

echo "Latest Backup"
echo "-------------"
echo "Date      : $DATE"
echo

echo "Checking files..."

FILES_OK=true

for file in "$SOURCE" "$STRUCTURE" "$PUBSPEC" "$MANIFEST"
do
    if [ -f "$file" ]; then
        SIZE=$(du -h "$file" | awk '{print $1}')
        echo "OK : $(basename "$file") ($SIZE)"
    else
        echo "MISSING : $(basename "$file")"
        FILES_OK=false
    fi
done

echo

if [ "$FILES_OK" = false ]; then
    echo "Backup tidak lengkap."
    exit 1
fi

echo "======================================"
echo " Backup Information"
echo "======================================"

cat "$MANIFEST"

echo
echo "======================================"

echo "Restore Assistant"

echo
echo "Backup source berada di:"
echo "$SOURCE"

echo
echo "Project structure berada di:"
echo "$STRUCTURE"

echo
echo "Restore otomatis belum dilakukan."

echo
echo "Backup source menggunakan format teks sehingga dapat digunakan untuk:"
echo
echo " - Audit source code"
echo " - Recovery file tertentu"
echo " - Copy & Paste manual"
echo " - Dokumentasi proyek"

echo
echo "Status : READY"