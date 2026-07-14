# Malprax Coding Standards

Version 1.0

> "Consistency is more important than cleverness."

---

# 1. Purpose

Dokumen ini menjelaskan standar penulisan kode untuk seluruh proyek Malprax.

Tujuannya adalah:

- Konsistensi
- Keterbacaan
- Maintainability
- Scalability
- Mempermudah onboarding developer baru

Semua proyek Malprax wajib mengikuti standar ini.

---

# 2. General Principles

Prioritaskan:

1. Readability
2. Simplicity
3. Reusability
4. Testability
5. Maintainability

Kode dibaca jauh lebih sering daripada ditulis.

---

# 3. File Naming

Gunakan snake_case.

Benar:

home_view.dart
project_repository.dart
user_controller.dart

Salah:

HomeView.dart
ProjectRepository.dart

---

# 4. Class Naming

Gunakan PascalCase.

Benar:

HomeView

ProjectController

ProjectRepository

---

# 5. Variable Naming

Gunakan camelCase.

Benar:

projectList

currentUser

selectedPackage

Salah:

Project_List

CURRENT_USER

---

# 6. Constant Naming

Gunakan camelCase untuk konstanta Dart.

```dart
const appName = "Portfolio";
```

Untuk static:

```dart
class AppStrings {
  static const home = "Home";
}
```

---

# 7. Function Rules

Fungsi sebaiknya hanya melakukan satu pekerjaan.

Hindari fungsi dengan panjang lebih dari ±40 baris.

Jika terlalu panjang, pecah menjadi helper function.

---

# 8. Widget Rules

Jika widget lebih dari ±200 baris, pertimbangkan untuk memecahnya menjadi beberapa widget kecil.

Gunakan folder:

```
widgets/
```

Contoh:

```
project_card.dart
project_header.dart
project_footer.dart
```

---

# 9. Controller Rules

Controller bertugas untuk:

- State Management
- Validasi
- Navigasi
- Memanggil Repository

Controller tidak boleh:

- Memanggil database secara langsung
- Parsing JSON
- Mengandung kode UI

---

# 10. Repository Rules

Repository adalah satu-satunya pintu akses data.

Semua Controller harus menggunakan Repository.

Repository bertugas:

- Mengambil data
- Menyimpan data
- Cache
- Mapping Model

---

# 11. Provider Rules

Provider hanya menangani komunikasi dengan sumber data:

- REST API
- PocketBase
- Supabase
- Hive
- SQLite

Tidak boleh ada business logic di Provider.

---

# 12. Model Rules

Model hanya berisi representasi data.

Contoh:

```dart
Project
User
Article
```

Model tidak boleh mengandung logika bisnis yang kompleks.

---

# 13. Comments

Gunakan komentar untuk menjelaskan *mengapa* suatu keputusan dibuat, bukan *apa* yang dilakukan kode.

Kurangi komentar yang hanya mengulang isi kode.

---

# 14. Imports

Urutan import:

1. Dart SDK
2. Flutter
3. Package eksternal
4. Package internal
5. Relative import

Pisahkan dengan satu baris kosong.

---

# 15. Error Handling

Jangan mengabaikan error.

Gunakan mekanisme yang konsisten (misalnya Result, Exception Handling, atau Failure object) dan tampilkan pesan yang sesuai di UI.

---

# 16. Logging

Jangan gunakan:

```dart
print();
```

Gunakan logger terpusat.

Contoh:

```dart
logger.i("Project loaded");
logger.w("Network timeout");
logger.e(error);
```

---

# 17. Magic Numbers

Hindari angka yang langsung ditulis di dalam kode.

Salah:

```dart
padding: EdgeInsets.all(16)
```

Lebih baik:

```dart
padding: EdgeInsets.all(AppSpacing.md)
```

---

# 18. Colors

Jangan menggunakan warna secara langsung.

Salah:

```dart
Colors.blue
```

Benar:

```dart
AppTheme.primary
```

---

# 19. Strings

Jangan hardcode string yang dipakai berulang.

Gunakan:

```dart
AppStrings.home
```

---

# 20. Assets

Semua asset dikelola melalui satu file.

```dart
AppAssets.logo
AppAssets.bannerHome
AppAssets.defaultAvatar
```

---

# 21. Responsive Design

Gunakan layout adaptif.

Hindari ukuran tetap jika memungkinkan.

Gunakan breakpoint untuk Mobile, Tablet, Desktop, dan Wide Desktop.

---

# 22. Testing

Minimal:

- Unit Test untuk business logic.
- Widget Test untuk komponen penting.
- Integration Test untuk alur kritis.

---

# 23. Git Commit Message

Gunakan format sederhana dan konsisten:

```
feat: add project detail page
fix: resolve duplicate route
refactor: simplify project controller
docs: update developer handbook
test: add repository unit tests
chore: update dependencies
```

---

# 24. Pull Request Checklist

Sebelum merge:

- [ ] Build berhasil
- [ ] Tidak ada warning penting
- [ ] Tidak ada unused import
- [ ] Sudah diformat
- [ ] Dokumentasi diperbarui bila diperlukan
- [ ] Perubahan sudah diuji

---

# 25. Definition of Done

Sebuah fitur dianggap selesai jika:

- Berfungsi sesuai kebutuhan.
- Kode mengikuti Coding Standards.
- Tidak menghasilkan error.
- Responsive.
- Memiliki loading, empty, dan error state.
- Dokumentasi terkait telah diperbarui.