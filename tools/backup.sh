#!/usr/bin/env bash

set -euo pipefail

PROJECT_NAME=$(basename "$PWD")
DATE=$(date "+%Y_%m_%d_%H_%M")
BACKUP_DIR="backup"
IGNORE_FILE="backup.ignore"

SOURCE_FILE="$BACKUP_DIR/source_$DATE.txt"
STRUCTURE_FILE="$BACKUP_DIR/structure_$DATE.txt"
PUBSPEC_FILE="$BACKUP_DIR/pubspec_$DATE.yaml"
MANIFEST_FILE="$BACKUP_DIR/manifest_$DATE.json"
LOG_FILE="$BACKUP_DIR/backup_$DATE.log"

MAX_SIZE=$((100 * 1024 * 1024))

mkdir -p "$BACKUP_DIR"

echo "======================================"
echo " Malprax Developer Toolkit - Backup"
echo "======================================"
echo "Project : $PROJECT_NAME"
echo "Date    : $DATE"
echo

if [ ! -f "$IGNORE_FILE" ]; then

  echo
  echo "$IGNORE_FILE not found."
  echo "Creating default backup.ignore..."
  echo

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

fi

echo "Starting backup..." > "$LOG_FILE"

echo "Exporting project structure..."

tree \
  -I ".git|.dart_tool|build|backup|Pods|node_modules|.idea|.vscode|.gradle" \
  > "$STRUCTURE_FILE" 2>/dev/null || true

if [ -f "pubspec.yaml" ]; then
  cp pubspec.yaml "$PUBSPEC_FILE"
fi

should_ignore() {
  local file="$1"

  while IFS= read -r pattern; do
    pattern="${pattern#"${pattern%%[![:space:]]*}"}"
    pattern="${pattern%"${pattern##*[![:space:]]}"}"

    [ -z "$pattern" ] && continue
    [[ "$pattern" == \#* ]] && continue

    pattern="${pattern#./}"

    if [[ "$pattern" == */ ]]; then
      pattern="${pattern%/}"

      if [[ "$file" == "$pattern" || "$file" == "$pattern/"* || "$file" == */"$pattern/"* ]]; then
        return 0
      fi
    else
      if [[ "$file" == $pattern || "$file" == */$pattern ]]; then
        return 0
      fi
    fi
  done < "$IGNORE_FILE"

  return 1
}

echo "Exporting source files..."

: > "$SOURCE_FILE"

while IFS= read -r file; do
  relative_file="${file#./}"

  if should_ignore "$relative_file"; then
    continue
  fi

  echo "==================================================" >> "$SOURCE_FILE"
  echo "FILE: $file" >> "$SOURCE_FILE"
  echo "==================================================" >> "$SOURCE_FILE"
  echo >> "$SOURCE_FILE"

  cat "$file" >> "$SOURCE_FILE"
  echo >> "$SOURCE_FILE"
  echo >> "$SOURCE_FILE"

  CURRENT_SIZE=$(stat -f%z "$SOURCE_FILE" 2>/dev/null || stat -c%s "$SOURCE_FILE")

  if [ "$CURRENT_SIZE" -gt "$MAX_SIZE" ]; then
    echo "ERROR: Backup source exceeds 100 MB." | tee -a "$LOG_FILE"
    echo "Possible recursive or oversized backup detected."
    rm -f "$SOURCE_FILE"
    exit 1
  fi
done < <(
  find . \
    -type f \
    \( \
      -name "*.dart" -o \
      -name "*.yaml" -o \
      -name "*.yml" -o \
      -name "*.json" -o \
      -name "*.md" -o \
      -name "*.xml" -o \
      -name "*.gradle" -o \
      -name "*.kts" -o \
      -name "*.kt" -o \
      -name "*.java" -o \
      -name "*.swift" -o \
      -name "*.m" -o \
      -name "*.h" -o \
      -name "*.properties" -o \
      -name "*.html" -o \
      -name "*.css" -o \
      -name "*.js" -o \
      -name "*.ts" -o \
      -name "*.sh" \
    \) \
    -print | sort
)

FILES=$(grep -c "^FILE:" "$SOURCE_FILE" || true)
LINES=$(wc -l < "$SOURCE_FILE" | tr -d ' ')
SIZE=$(du -h "$SOURCE_FILE" | awk '{print $1}')

SECURITY_MATCHES=$(grep -Ein \
  "BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY|api[_-]?key|client[_-]?secret|access[_-]?token|password[[:space:]]*[:=]" \
  "$SOURCE_FILE" || true)

SECURITY_STATUS="clean"

if [ -n "$SECURITY_MATCHES" ]; then
  SECURITY_STATUS="warning"

  {
    echo
    echo "WARNING: Possible sensitive content detected:"
    echo "$SECURITY_MATCHES"
  } >> "$LOG_FILE"
fi

cat > "$MANIFEST_FILE" <<EOF
{
  "project": "$PROJECT_NAME",
  "date": "$DATE",
  "source_file": "$(basename "$SOURCE_FILE")",
  "structure_file": "$(basename "$STRUCTURE_FILE")",
  "pubspec_file": "$(basename "$PUBSPEC_FILE")",
  "ignore_file": "$IGNORE_FILE",
  "files": $FILES,
  "lines": $LINES,
  "size": "$SIZE",
  "security_status": "$SECURITY_STATUS",
  "status": "success"
}
EOF

echo "Backup completed." >> "$LOG_FILE"

echo
echo "======================================"
echo " Backup Success"
echo "======================================"
echo "Project  : $PROJECT_NAME"
echo "Files    : $FILES"
echo "Lines    : $LINES"
echo "Size     : $SIZE"
echo "Security : $SECURITY_STATUS"
echo "Output   : $BACKUP_DIR"
echo "======================================"

if [ "$SECURITY_STATUS" = "warning" ]; then
  echo
  echo "PERINGATAN:"
  echo "Kemungkinan credential ditemukan."
  echo "Periksa file berikut sebelum dibagikan:"
  echo "  $LOG_FILE"
fi