#!/usr/bin/env bash

PROJECT_ROOT=$(cd "$(dirname "$0")/.." && pwd)
PROJECT_NAME=$(basename "$PROJECT_ROOT")
BACKUP_ROOT="$(dirname "$PROJECT_ROOT")/malprax_backups/$PROJECT_NAME"
TIMESTAMP=$(date "+%Y_%m_%d_%H_%M_%S")
BACKUP_FILE="$BACKUP_ROOT/${PROJECT_NAME}_$TIMESTAMP.tar.gz"

mkdir -p "$BACKUP_ROOT"

echo "================================================"
echo " Malprax Project Backup"
echo "================================================"
echo
echo "Project:"
echo "$PROJECT_ROOT"
echo
echo "Destination:"
echo "$BACKUP_FILE"
echo

cd "$PROJECT_ROOT" || exit 1

tar \
  --exclude=".git" \
  --exclude=".dart_tool" \
  --exclude="build" \
  --exclude=".idea" \
  --exclude=".vscode" \
  --exclude="backup" \
  --exclude=".backup" \
  --exclude="*.bak" \
  -czf "$BACKUP_FILE" \
  .

STATUS=$?

if [ "$STATUS" -ne 0 ]; then
  echo
  echo "Backup failed."
  exit 1
fi

echo
echo "Backup completed successfully."
echo

ls -lh "$BACKUP_FILE"
