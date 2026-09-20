#!/bin/bash
# Script Validator Arsitektur GetX / PostGetX
# Menjamin seluruh file dan class mematuhi konvensi GetX Clean Architecture

echo "🔍 Memulai Validasi Arsitektur GetX (Shell Script)..."
echo "===================================================="

MODULES_DIR="lib/app/modules"

if [ ! -d "$MODULES_DIR" ]; then
  echo "⚠️ Folder $MODULES_DIR belum ditemukan."
  exit 1
fi

ERRORS=0

for MODULE in "$MODULES_DIR"/*/; do
  if [ -d "$MODULE" ]; then
    MODULE_NAME=$(basename "$MODULE")
    echo ""
    echo "📁 Memeriksa Modul: $MODULE_NAME"

    # 1. Cek Sub-folder
    [ ! -d "${MODULE}bindings" ] && echo "  ❌ ERROR: Folder bindings/ tidak ditemukan pada modul $MODULE_NAME" && ((ERRORS++))
    [ ! -d "${MODULE}controllers" ] && echo "  ❌ ERROR: Folder controllers/ tidak ditemukan pada modul $MODULE_NAME" && ((ERRORS++))
    [ ! -d "${MODULE}views" ] && echo "  ❌ ERROR: Folder views/ tidak ditemukan pada modul $MODULE_NAME" && ((ERRORS++))

    # 2. Cek File di views/
    if [ -d "${MODULE}views" ]; then
      for FILE in "${MODULE}views"/*; do
        if [ -f "$FILE" ]; then
          FILENAME=$(basename "$FILE")

          # Cek _page.dart
          if [[ "$FILENAME" == *"_page.dart"* ]]; then
            echo "  ❌ ERROR: File '$FILENAME' menggunakan nama _page.dart! (Wajib: _view.dart)"
            ((ERRORS++))
          fi

          # Cek akhiran _view.dart
          if [[ "$FILENAME" != *"_view.dart"* ]]; then
            echo "  ❌ ERROR: File '$FILENAME' tidak berakhiran _view.dart"
            ((ERRORS++))
          fi

          # Cek GetView dan Get.put
          if ! grep -q "extends GetView<" "$FILE"; then
            echo "  ❌ WARNING: '$FILENAME' tidak meng-extend GetView<T>"
            ((ERRORS++))
          fi

          if grep -q "Get.put(" "$FILE"; then
            echo "  ❌ ERROR: Terdapat 'Get.put()' di dalam '$FILENAME'! Inisialisasi wajib di Binding."
            ((ERRORS++))
          fi
        fi
      done
    fi
  fi
done

echo ""
echo "===================================================="
if [ $ERRORS -eq 0 ]; then
  echo "🎉 VALIDASI SUKSES: Seluruh modul 100% patuh pada konvensi PostGetX!"
  exit 0
else
  echo "❌ VALIDASI GAGAL: Ditemukan $ERRORS pelanggaran konvensi."
  exit 1
fi
