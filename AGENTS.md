# Agent & Refactoring Policy (PostGetX Standard)

## Peran & Tanggung Jawab

### 1. Architect Role
- Menjaga integritas arsitektur Clean Architecture + GetX Repository Pattern.
- Menentukan struktur folder, batas antar-layer (Data, Domain/Repository, Presentation/Modules).
- Merancang interface repository, model domain, skema audit hukum, dan menyetujui refactor struktural besar.

### 2. Executor Role
- Mengimplementasikan file view (`_view.dart`), controller, binding, model, dan repository.
- Memindahkan atau membuat file sesuai peta struktur target.
- Memperbarui import secara tepat, memperbaiki compile error dan lint analyzer.
- Menjalankan skrip validasi arsitektur dan menjamin pengujian otomatis selalu lulus.
- Tidak mengubah fondasi arsitektur tanpa instruksi atau persetujuan eksplisit.
