# Malprax Developer Toolkit

**Version 1.0**

---

## 1. Tujuan

Malprax Developer Toolkit adalah kumpulan shell script untuk menyeragamkan workflow pengembangan pada seluruh project Malprax.

Toolkit membantu developer menjalankan proses:

- Backup source code dan struktur project
- Pemulihan environment project
- Instalasi dependency
- Analisis statis kode
- Format kode
- Testing
- Menjalankan aplikasi
- Build release
- Pemeriksaan environment
- Export struktur project
- Pemeriksaan statistik project

Semua script disimpan dalam folder:

```text
tools/
```

Toolkit harus dijalankan dari root project, yaitu folder yang berisi `pubspec.yaml`.

---

## 2. Persiapan Awal

Berikan izin eksekusi kepada seluruh script:

```bash
chmod +x tools/*.sh
```

Perintah ini umumnya hanya perlu dijalankan satu kali setelah project:

- Di-clone dari repository
- Dipindahkan ke komputer baru
- Diekstrak dari arsip
- Mendapat script baru

Untuk mempersiapkan project secara otomatis, jalankan:

```bash
./tools/install.sh
```

---

## 3. Struktur Toolkit

```text
tools/
├── analyze.sh
├── backup.sh
├── build_android.sh
├── build_ios.sh
├── build_web.sh
├── clean_project.sh
├── doctor.sh
├── format.sh
├── install.sh
├── project_info.sh
├── pub_get.sh
├── release.sh
├── restore.sh
├── run_android.sh
├── run_ios.sh
├── run_web.sh
├── stats.sh
├── test.sh
└── tree_export.sh
```

---

## 4. Daftar Perintah

### 4.1 `backup.sh`

Membuat backup source code, struktur folder, `pubspec.yaml`, manifest, dan log proses backup.

```bash
./tools/backup.sh
```

Output disimpan dalam folder:

```text
backup/
```

Contoh hasil:

```text
backup/
├── backup_YYYY_MM_DD_HH_MM.log
├── manifest_YYYY_MM_DD_HH_MM.json
├── pubspec_YYYY_MM_DD_HH_MM.yaml
├── source_YYYY_MM_DD_HH_MM.txt
└── structure_YYYY_MM_DD_HH_MM.txt
```

Fungsi setiap file:

| File | Fungsi |
|---|---|
| `source_*.txt` | Berisi source code project dalam satu file teks |
| `structure_*.txt` | Berisi struktur folder project |
| `pubspec_*.yaml` | Salinan dependency dan konfigurasi Flutter |
| `manifest_*.json` | Metadata hasil backup |
| `backup_*.log` | Catatan proses backup |

File `source_*.txt` dapat digunakan untuk:

- Audit source code
- Code review
- Debugging
- Dokumentasi
- Pemeriksaan oleh AI assistant
- Pemulihan manual file tertentu

> Backup source bukan pengganti Git dan bukan mekanisme restore otomatis penuh.

---

### 4.2 `clean_project.sh`

Membersihkan cache dan hasil build lama, lalu mengambil ulang dependency.

```bash
./tools/clean_project.sh
```

Proses utama:

```text
flutter clean
hapus .dart_tool
hapus build
flutter pub get
```

Gunakan script ini ketika:

- Hot reload menampilkan hasil lama
- Dependency bermasalah
- Build gagal karena cache
- File generated tidak sinkron
- Project dipindahkan ke komputer lain

---

### 4.3 `doctor.sh`

Memeriksa kesiapan environment pengembangan.

```bash
./tools/doctor.sh
```

Informasi yang diperiksa:

- Versi Flutter
- Hasil `flutter doctor -v`
- Versi Dart
- Ukuran project
- Ketersediaan tool penting

Gunakan sebelum melakukan debugging build Android, iOS, desktop, atau web.

---

### 4.4 `project_info.sh`

Menampilkan ringkasan teknis project.

```bash
./tools/project_info.sh
```

Informasi yang ditampilkan:

- Versi Flutter
- Ukuran project
- Jumlah file Dart
- Jumlah baris kode
- Dependency tree

---

### 4.5 `pub_get.sh`

Mengambil dependency berdasarkan `pubspec.yaml`.

```bash
./tools/pub_get.sh
```

Perintah utama:

```bash
flutter pub get
```

Gunakan setelah:

- Mengubah `pubspec.yaml`
- Menarik perubahan dari Git
- Menghapus `.dart_tool`
- Menambahkan package baru

---

### 4.6 `restore.sh`

Memulihkan environment build project.

```bash
./tools/restore.sh
```

Proses utama:

- Menjalankan `flutter clean`
- Menghapus `.dart_tool`
- Menghapus folder `build`
- Mengambil ulang dependency

> `restore.sh` tidak mengekstrak kembali source code dari `source_*.txt`. Script ini hanya memulihkan environment project agar dapat dibangun kembali.

---

### 4.7 `stats.sh`

Menampilkan statistik project.

```bash
./tools/stats.sh
```

Informasi yang ditampilkan:

- Jumlah file Dart
- Jumlah image
- Jumlah font
- Ukuran keseluruhan project

---

### 4.8 `tree_export.sh`

Mengekspor struktur folder project.

```bash
./tools/tree_export.sh
```

Output:

```text
backup/tree.txt
```

Gunakan untuk:

- Dokumentasi arsitektur
- Code review
- Pemeriksaan struktur module
- Diskusi teknis dengan developer lain

---

### 4.9 `analyze.sh`

Menjalankan analisis statis Flutter.

```bash
./tools/analyze.sh
```

Perintah utama:

```bash
flutter analyze
```

Target standar:

```text
No issues found!
```

Analyzer harus dijalankan sebelum commit dan release.

---

### 4.10 `format.sh`

Memformat source code Dart.

Format dan ubah file secara otomatis:

```bash
./tools/format.sh
```

Periksa format tanpa mengubah file:

```bash
./tools/format.sh check
```

Gunakan mode `check` pada pipeline release dan CI.

---

### 4.11 `test.sh`

Menjalankan seluruh test Flutter.

```bash
./tools/test.sh
```

Perintah utama:

```bash
flutter test
```

Test wajib berhasil sebelum merge dan release.

---

### 4.12 `run_web.sh`

Menjalankan aplikasi pada Chrome.

```bash
./tools/run_web.sh
```

Setara dengan:

```bash
flutter run -d chrome
```

---

### 4.13 `run_android.sh`

Menjalankan aplikasi pada perangkat atau emulator Android.

```bash
./tools/run_android.sh <device-id>
```

Lihat daftar device:

```bash
flutter devices
```

Contoh:

```bash
./tools/run_android.sh emulator-5554
```

---

### 4.14 `run_ios.sh`

Menjalankan aplikasi pada iPhone atau iOS Simulator.

```bash
./tools/run_ios.sh <device-id>
```

Lihat daftar device:

```bash
flutter devices
```

Script ini hanya dapat digunakan pada macOS.

---

### 4.15 `build_web.sh`

Membuat Flutter Web release build.

```bash
./tools/build_web.sh
```

Output:

```text
build/web/
```

---

### 4.16 `build_android.sh`

Membuat Android release build.

Android App Bundle:

```bash
./tools/build_android.sh
```

atau:

```bash
./tools/build_android.sh appbundle
```

APK:

```bash
./tools/build_android.sh apk
```

Output umum:

```text
build/app/outputs/
```

> Release production memerlukan application ID, version, signing configuration, dan keystore yang benar.

---

### 4.17 `build_ios.sh`

Membuat iOS release build.

Build tanpa code signing:

```bash
./tools/build_ios.sh
```

Build signed:

```bash
./tools/build_ios.sh signed
```

Build IPA:

```bash
./tools/build_ios.sh ipa
```

Script ini hanya dapat digunakan pada macOS.

> Build signed dan IPA memerlukan Apple Developer account, certificate, provisioning profile, dan konfigurasi Xcode yang benar.

---

### 4.18 `release.sh`

Menjalankan pipeline pemeriksaan dan build release.

Web:

```bash
./tools/release.sh web
```

Android App Bundle:

```bash
./tools/release.sh android
```

APK:

```bash
./tools/release.sh apk
```

iOS:

```bash
./tools/release.sh ios
```

Semua target yang didukung:

```bash
./tools/release.sh all
```

Pipeline meliputi:

1. Mengambil dependency
2. Memeriksa format
3. Menjalankan analyzer
4. Menjalankan test
5. Membuat release build

Pipeline dihentikan jika salah satu proses gagal.

---

### 4.19 `install.sh`

Mempersiapkan project setelah pertama kali di-clone.

```bash
./tools/install.sh
```

Proses utama:

- Memastikan Flutter tersedia
- Memberikan izin eksekusi kepada script
- Mengambil dependency
- Menjalankan analyzer

---

## 5. Workflow Harian

### Sebelum mulai coding

```bash
./tools/pub_get.sh
./tools/analyze.sh
./tools/run_web.sh
```

Tidak semua perintah harus dijalankan setiap hari. `pub_get.sh` diperlukan terutama ketika dependency berubah.

### Setelah selesai coding

```bash
./tools/format.sh
./tools/analyze.sh
./tools/test.sh
./tools/backup.sh
```

---

## 6. Workflow Sebelum Commit

Jalankan:

```bash
./tools/format.sh
./tools/analyze.sh
./tools/test.sh
./tools/backup.sh
git status
```

Checklist:

- [ ] Source code sudah diformat
- [ ] Analyzer tidak menemukan error
- [ ] Test berhasil
- [ ] Tidak ada unused import
- [ ] Tidak ada file sementara
- [ ] Tidak ada secret atau credential
- [ ] Backup terbaru tersedia
- [ ] Git status telah diperiksa
- [ ] Dokumentasi diperbarui bila diperlukan

---

## 7. Workflow Sebelum Release

### Web

```bash
./tools/release.sh web
```

### Android

```bash
./tools/release.sh android
```

### iOS

```bash
./tools/release.sh ios
```

Checklist release:

- [ ] Version dan build number diperbarui
- [ ] `CHANGELOG.md` diperbarui
- [ ] Analyzer bersih
- [ ] Seluruh test berhasil
- [ ] Asset production tersedia
- [ ] API production dipilih
- [ ] Environment production diperiksa
- [ ] Signing configuration tersedia
- [ ] Application ID atau bundle identifier benar
- [ ] Privacy policy tersedia bila diperlukan
- [ ] Backup terbaru dibuat
- [ ] Release build diuji pada perangkat nyata

---

## 8. Aturan Pengembangan Script

Setiap script wajib:

- Menggunakan shebang yang valid
- Berada dalam folder `tools/`
- Menggunakan nama file `snake_case`
- Dijalankan dari root project
- Menggunakan `set -euo pipefail` jika sesuai
- Menghentikan proses ketika terjadi kegagalan penting
- Menampilkan pesan proses yang jelas
- Tidak menghapus source code pengguna
- Tidak menyimpan password, token, atau secret
- Tidak bergantung pada path komputer pribadi
- Mendukung macOS dan Linux jika memungkinkan
- Mendokumentasikan argument yang didukung
- Diperbarui dalam dokumen ini ketika ditambah atau diubah

Contoh shebang standar:

```bash
#!/usr/bin/env bash

set -euo pipefail
```

---

## 9. Keamanan Backup

Backup tidak boleh memuat:

- `.env`
- API key
- Access token
- Password
- Service account
- Signing key
- Keystore
- Certificate pribadi
- Provisioning profile
- Database production
- File credential pribadi
- File cache besar
- File build
- Dependency hasil generate

Folder dan file yang sebaiknya dikecualikan:

```text
.git/
.dart_tool/
build/
backup/
ios/Pods/
node_modules/
.env
*.jks
*.keystore
*.p12
*.mobileprovision
google-services.json
GoogleService-Info.plist
```

Setiap perubahan pada `backup.sh` harus ditinjau untuk memastikan tidak ada data sensitif yang ikut tersalin.

> Backup yang sudah telanjur memuat secret harus dianggap bocor. Secret tersebut harus segera dirotasi.

---

## 10. Hubungan Backup dengan Git

Backup dan Git memiliki fungsi berbeda.

### Git digunakan untuk:

- Version control
- Riwayat perubahan
- Branching
- Collaboration
- Rollback commit

### Malprax backup digunakan untuk:

- Snapshot source dalam satu file
- Audit cepat
- Pemeriksaan oleh AI assistant
- Dokumentasi struktur
- Arsip tambahan
- Pemulihan manual

Backup tidak boleh menggantikan penggunaan Git.

---

## 11. Penambahan Script Baru

Sebelum menambahkan script baru, pastikan:

1. Belum ada script dengan fungsi yang sama.
2. Nama file mengikuti `snake_case`.
3. Script memiliki tujuan yang jelas.
4. Script tidak membahayakan source code.
5. Script memiliki validasi error.
6. Script diuji pada environment yang sesuai.
7. Dokumentasi script ditambahkan ke file ini.
8. Developer Handbook diperbarui bila workflow berubah.

---

## 12. Troubleshooting

### Permission denied

```bash
chmod +x tools/*.sh
```

### Flutter tidak ditemukan

```bash
flutter --version
```

Pastikan Flutter tersedia dalam `PATH`.

### Dependency bermasalah

```bash
./tools/clean_project.sh
```

### Analyzer gagal

```bash
./tools/analyze.sh
```

Perbaiki seluruh error sebelum menjalankan release.

### Test gagal

```bash
./tools/test.sh
```

Jangan melewati test hanya agar build berhasil.

### Build menggunakan cache lama

```bash
./tools/restore.sh
```

### Device tidak ditemukan

```bash
flutter devices
```

Pastikan emulator, simulator, atau perangkat fisik telah aktif.

---

## 13. Prinsip Utama

> Satu workflow, satu standar, untuk seluruh project Malprax.

Toolkit harus:

- Mengurangi pekerjaan berulang
- Mencegah kesalahan manual
- Menjaga konsistensi antaraplikasi
- Mempermudah onboarding developer
- Membantu debugging
- Mendukung proses release yang aman
- Tetap sederhana dan mudah dipahami

Toolkit tidak boleh menambah kompleksitas tanpa memberikan manfaat nyata.

---

## 14. Definition of Done untuk Toolkit

Sebuah script dianggap selesai apabila:

- [ ] Berjalan dari root project
- [ ] Memiliki nama dan tujuan yang jelas
- [ ] Menangani kegagalan penting
- [ ] Tidak merusak source code
- [ ] Tidak membocorkan credential
- [ ] Memiliki output yang mudah dipahami
- [ ] Telah diuji
- [ ] Telah diberi izin eksekusi
- [ ] Telah didokumentasikan dalam file ini