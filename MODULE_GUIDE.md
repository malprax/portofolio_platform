# Module Roadmap & Status Guide (PostGetX Alignment)

Panduan status dan ketergantungan modul GetX pada platform portofolio dosen:

| Module Name | Description | Status | Layer Dependencies |
| :--- | :--- | :--- | :--- |
| `landing` | Landing page portofolio publik & pricing table 4 tier | Ready | `LecturerRepository`, `AuthService` |
| `payment` | Pembayaran QRIS Zero-Fee, kode unik, & legal audit log | Ready | `PaymentRepository`, `LegalAuditLogModel` |
| `portfolio_crud` | Form CRUD Tri Dharma, upload foto 3x4, logo kampus & mitra | Ready | `TriDharmaRepository`, `MediaStorageProvider` |
| `pddikti_sync` | Integrasi narik data NIDN dari PDDikti + fallback manual | Ready | `PddiktiProvider`, `LecturerRepository` |
| `cv_generator` | Engine Generator PDF CV (ATS, Executive, Serdos Resmi) | Ready | `LecturerRepository`, `TriDharmaRepository` |
| `accreditation_b2b` | Dashboard Taskforce Prodi Multi-NIDN 1 Kode Prodi | Ready | `AccreditationRepository` |
| `auth` | Halaman Login & Registrasi Pembelian Portofolio GoPay | Ready | `AuthService`, `PaymentRepository` |
| `profile` | Dashboard Pengaturan Profil Dosen & Pemilihan Template | Ready | `AuthService`, `LecturerRepository` |
