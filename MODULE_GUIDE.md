# Module Roadmap & Status Guide (PostGetX Alignment)

| Module Name | Description | Status | Layer Dependencies |
| :--- | :--- | :--- | :--- |
| `landing` | Landing page portofolio publik dosen | Ready | `LecturerRepository` |
| `portfolio_crud` | Form input Tri Dharma (Mengajar, Penelitian, Pengabdian) | Ready | `TriDharmaRepository` |
| `pddikti_sync` | Integrasi narik data NIDN dari PDDikti | Ready | `PddiktiProvider`, `LecturerRepository` |
| `cv_generator` | Engine Generator PDF CV (Standard, Modern, Executive) | Ready | `LecturerRepository`, PDF Helper |
| `payment` | Pembayaran QRIS Zero-Fee Kode Unik | Ready | `PaymentRepository` |
| `accreditation_b2b` | Dashboard Agregator Multi-NIDN Borang Prodi | Ready | `AccreditationRepository` |
