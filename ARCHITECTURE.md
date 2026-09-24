# Architecture & Layer Guidelines (PostGetX Alignment)

## 1. Arsitektur Utama
Proyek ini mengadopsi **Clean Architecture + GetX Repository Pattern** secara penuh mengikuti standar acuan repositori `postgetx`.

```text
lib/
├── app/
│   ├── bindings/             # Global initial bindings
│   ├── core/                 # App configs, services, helpers, constants
│   ├── data/                 # Data Layer
│   │   ├── models/           # Data Transfer Objects / Entities
│   │   ├── providers/        # REST (PDDikti GetConnect), Local Storage, Media Storage
│   │   └── repositories/     # Repository Interfaces & Implementations
│   ├── middleware/           # Route Guards & Feature Gate (Free vs Pro / B2B)
│   ├── modules/              # GetX Feature Modules (Bindings, Controllers, Views)
│   │   ├── accreditation_b2b/
│   │   ├── auth/
│   │   ├── cv_generator/
│   │   ├── landing/
│   │   ├── payment/
│   │   ├── pddikti_sync/
│   │   ├── portfolio_crud/
│   │   └── profile/
│   ├── routes/               # GetPage Routing Definition (AppRoutes & AppPages)
│   ├── shared/               # Reusable Widgets, Layouts, Components
│   └── theme/                # Theme, Typography, Colors, Spacing
└── main.dart
```

## 2. Aturan Kunci Layering & Konvensi
1. **Views**: Hanya bertanggung jawab menampilkan antarmuka (UI).
   - Penamaan file **WAJIB** berakhiran `_view.dart` (DILARANG menggunakan `_page.dart`).
   - Setiap view **WAJIB** meng-extend `GetView<TController>`.
2. **Controllers**: Mengelola state reaktif dan logika bisnis.
   - Wajib menerima dependensi melalui `Repository` interface via constructor injection.
3. **Bindings**: Menginjeksi Controller & Repository via `Get.lazyPut()`.
   - **DILARANG KERAS** memanggil `Get.put()` langsung di dalam metode `build()` UI.
4. **Repositories**: Abstraksi data layer untuk memisahkan Controller dari sumber data (PDDikti API, Local DB, Storage).
5. **Feature Gating**: Pembatasan akses fitur berbayar (Yunior Pro, Senior Pro, Taskforce B2B) dikontrol melalui `FeatureGateMiddleware`.
