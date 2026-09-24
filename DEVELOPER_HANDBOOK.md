# Developer Handbook

## 1. Standar Pengoperasian & Alur Kerja
- **Arsitektur**: Mengacu pada `ARCHITECTURE.md` (Clean Architecture + PostGetX Standard).
- **Struktur Modul**: Setiap modul di `lib/app/modules/` wajib memiliki 3 sub-folder:
  - `bindings/`: File `[modul]_binding.dart`
  - `controllers/`: File `[modul]_controller.dart`
  - `views/`: File `[modul]_view.dart` (Dilarang menggunakan akhiran `_page.dart`)
- **Aturan View**: Wajib `extends GetView<TController>`. Dilarang memanggil `Get.put()` langsung di UI.

## 2. Alat Validasi Lokal (Quality Control)
Sebelum melakukan commit atau rilis, jalankan pengujian berikut:
```bash
# 1. Validasi konvensi arsitektur PostGetX
bash tools/validate_architecture.sh
python3 tools/validate_architecture.py

# 2. Analisis kode statis Flutter
flutter analyze

# 3. Pengujian unit & widget
flutter test
```
Seluruh pemeriksaan wajib menghasilkan 0 error / pass.
