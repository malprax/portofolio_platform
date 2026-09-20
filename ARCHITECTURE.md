# Architecture & Layer Guidelines (PostGetX Alignment)

## 1. Arsitektur Utama
Proyek ini mengadopsi **Clean Architecture + GetX Repository Pattern** persis seperti repositori `postgetx`.

```text
lib/
├── app/
│   ├── data/
│   │   ├── models/           # Data Transfer Objects / Entities
│   │   ├── providers/        # REST & Local Storage Data Source
│   │   └── repositories/     # Repository Interfaces & Implementations
│   ├── middleware/           # Route Guards & Feature Gates
│   ├── modules/              # GetX Feature Modules (Bindings, Controllers, Views)
│   ├── routes/               # GetPage Routing Definition
│   └── utils/                # Theme, Helpers, Shared Widgets
└── main.dart
```

## 2. Aturan Kunci Layering
1. **Views**: Hanya bertanggung jawab menampilkan UI. Wajib meng-extend `GetView<TController>`. Penamaan file WAJIB berakhiran `_view.dart`.
2. **Controllers**: Mengelola state & logika bisnis. Wajib menerima dependensi melalui `RepositoryInterface`.
3. **Bindings**: Menginjeksi Controller & Repository via `Get.lazyPut()`. Dilarang panggil `Get.put()` langsung di UI.
4. **Repositories**: Abstraksi data layer untuk memisahkan Controller dari sumber data (PDDikti API, Local DB, Email Parser).
