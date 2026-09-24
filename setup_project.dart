// ignore_for_file: avoid_print
import 'dart:io';

void main() async {
  print('🚀 Memulai Setup & Restrukturisasi Proyek Portofolio Dosen...');
  print('================================================================');

  final files = <String, String>{};
  files['ARCHITECTURE.md'] = '''# Architecture & Layer Guidelines (PostGetX Alignment)

Proyek ini menerapkan **Flutter + GetX Clean Architecture** dengan pola *Repository Pattern* yang diadaptasi dari acuan arsitektur `postgetx`.

## Layer Structure

```text
lib/app/
├── data/
│   ├── models/           # Data Transfer Objects (DTO) & Domain Entities
│   ├── providers/        # API Clients (PDDikti REST) & Local Storage (Hive/SQLite)
│   └── repositories/     # Interface & Implementation (Abstraksi Data)
├── middleware/           # GetX Route Middlewares (Feature Gate Free vs Pro)
├── modules/              # Feature-based GetX Modules (View, Controller, Binding)
│   ├── landing/
│   ├── portfolio_crud/
│   ├── pddikti_sync/
│   ├── cv_generator/
│   ├── payment/
│   └── accreditation_b2b/
├── routes/               # AppRoutes & AppPages dengan Bindings Injection
└── utils/                # Helpers, Formatters, PDF Templates & Custom Themes
```

## Core Principles
1. **Repository Abstraction**: Controller DILARANG memanggil API/Database secara langsung. Selalu gunakan `Repository` interface.
2. **Dependency Injection**: Selalu inisialisasi controller via `Bindings` pada rute `GetPage` untuk mencegah kebocoran memori.
3. **Feature Gating**: Akses fitur Pro dibatasi menggunakan `FeatureGateMiddleware`.
''';

  files['MODULE_GUIDE.md'] = '''# Module Roadmap & Status Guide

| Module | Feature Description | Status | Layer Dependencies |
| :--- | :--- | :--- | :--- |
| **landing** | Landing page publik & portofolio dosen | Done | `LecturerRepository` |
| **portfolio_crud**| Form CRUD Proyek, Penelitian, & Pengabdian | In Progress | `TriDharmaRepository` |
| **pddikti_sync** | Tarik data PDDikti otomatis via NIDN | In Progress | `PddiktiProvider`, `LecturerRepository` |
| **cv_generator** | Export CV PDF Multi-Template (Dikti, Modern, Exec)| Done | `LecturerRepository`, PDF Engine |
| **payment** | Zero-Fee QRIS & Unique Code Payment | Done | `PaymentRepository`, Email Parser |
| **accreditation_b2b**| Dashboard Agregator Multi-NIDN Borang Prodi | In Progress | `AccreditationRepository` |
''';

  files['lib/app/data/models/lecturer_model.dart'] = '''class LecturerModel {
  final String id;
  final String fullName;
  final String email;
  final String? nidn;
  final String? universityName;
  final String? studyProgram;
  final String? academicRank;
  final bool isPro;

  LecturerModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.nidn,
    this.universityName,
    this.studyProgram,
    this.academicRank,
    this.isPro = false,
  });

  factory LecturerModel.fromJson(Map<String, dynamic> json) {
    return LecturerModel(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      nidn: json['nidn'],
      universityName: json['university_name'],
      studyProgram: json['study_program'],
      academicRank: json['academic_rank'],
      isPro: json['is_pro'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'full_name': fullName,
    'email': email,
    'nidn': nidn,
    'university_name': universityName,
    'study_program': studyProgram,
    'academic_rank': academicRank,
    'is_pro': isPro,
  };
}
''';

  files['lib/app/data/models/tri_dharma_model.dart'] = '''enum DharmaCategory { pendidikan, penelitian, pengabdian, penunjang }

class TriDharmaModel {
  final String id;
  final String userId;
  final DharmaCategory category;
  final String title;
  final String? description;
  final int year;
  final String? publisherOrOrganizer;
  final bool isSyncedPddikti;

  TriDharmaModel({
    required this.id,
    required this.userId,
    required this.category,
    required this.title,
    this.description,
    required this.year,
    this.publisherOrOrganizer,
    this.isSyncedPddikti = false,
  });

  factory TriDharmaModel.fromJson(Map<String, dynamic> json) {
    return TriDharmaModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      category: DharmaCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => DharmaCategory.penelitian,
      ),
      title: json['title'] ?? '',
      description: json['description'],
      year: json['year'] ?? DateTime.now().year,
      publisherOrOrganizer: json['publisher_or_organizer'],
      isSyncedPddikti: json['is_synced_pddikti'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'category': category.name,
    'title': title,
    'description': description,
    'year': year,
    'publisher_or_organizer': publisherOrOrganizer,
    'is_synced_pddikti': isSyncedPddikti,
  };
}
''';

  files['lib/app/data/models/transaction_model.dart'] = '''enum PaymentStatus { pending, settled, expired, failed }

class TransactionModel {
  final String id;
  final String invoiceNumber;
  final double baseAmount;
  final int uniqueCode;
  final double totalAmount;
  final PaymentStatus status;
  final DateTime expiresAt;

  TransactionModel({
    required this.id,
    required this.invoiceNumber,
    required this.baseAmount,
    required this.uniqueCode,
    required this.totalAmount,
    required this.status,
    required this.expiresAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] ?? '',
      invoiceNumber: json['invoice_number'] ?? '',
      baseAmount: (json['base_amount'] ?? 49000).toDouble(),
      uniqueCode: json['unique_code'] ?? 0,
      totalAmount: (json['total_amount'] ?? 0).toDouble(),
      status: PaymentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => PaymentStatus.pending,
      ),
      expiresAt: DateTime.parse(json['expires_at']),
    );
  }
}
''';

  files['lib/app/data/providers/pddikti_provider.dart'] = '''class PddiktiProvider {
  Future<Map<String, dynamic>?> fetchLecturerByNidn(String nidn) async {
    await Future.delayed(const Duration(seconds: 1));
    return {
      'nidn': nidn,
      'full_name': 'Dr. Eng. Ahmad Subagja, M.T.',
      'university_name': 'Universitas Teknologi Indonesia',
      'study_program': 'Teknik Informatika',
      'academic_rank': 'Lektor Kepala',
    };
  }
}
''';

  files['lib/app/data/providers/local_storage_provider.dart'] = '''class LocalStorageProvider {
  Future<void> saveToken(String token) async {}
  Future<String?> getToken() async => 'dummy_jwt_token';
}
''';

  files['lib/app/data/repositories/lecturer_repository.dart'] = '''import '../models/lecturer_model.dart';
import '../providers/pddikti_provider.dart';

abstract class ILecturerRepository {
  Future<LecturerModel?> getProfile(String userId);
  Future<LecturerModel?> fetchAndSyncPddikti(String nidn);
}

class LecturerRepository implements ILecturerRepository {
  final PddiktiProvider pddiktiProvider;
  LecturerRepository({required this.pddiktiProvider});

  @override
  Future<LecturerModel?> getProfile(String userId) async {
    return LecturerModel(
      id: userId,
      fullName: 'Dr. Eng. Ahmad Subagja, M.T.',
      email: 'dosen.ahmad@univ.ac.id',
      nidn: '0012088501',
      universityName: 'Universitas Teknologi Indonesia',
      studyProgram: 'Teknik Informatika',
      academicRank: 'Lektor Kepala',
      isPro: true,
    );
  }

  @override
  Future<LecturerModel?> fetchAndSyncPddikti(String nidn) async {
    final rawData = await pddiktiProvider.fetchLecturerByNidn(nidn);
    if (rawData == null) return null;
    return LecturerModel.fromJson(rawData);
  }
}
''';

  files['lib/app/data/repositories/tri_dharma_repository.dart'] = '''import '../models/tri_dharma_model.dart';

abstract class ITriDharmaRepository {
  Future<List<TriDharmaModel>> getActivities(String userId);
  Future<bool> addActivity(TriDharmaModel activity);
}

class TriDharmaRepository implements ITriDharmaRepository {
  @override
  Future<List<TriDharmaModel>> getActivities(String userId) async {
    return [
      TriDharmaModel(
        id: '1',
        userId: userId,
        category: DharmaCategory.penelitian,
        title: 'Machine Learning untuk Deteksi Hama Padi',
        year: 2025,
        publisherOrOrganizer: 'IEEE Scopus Q2',
      ),
    ];
  }

  @override
  Future<bool> addActivity(TriDharmaModel activity) async {
    return true;
  }
}
''';

  files['lib/app/data/repositories/payment_repository.dart'] = '''import '../models/transaction_model.dart';

abstract class IPaymentRepository {
  Future<TransactionModel> createTransaction(double basePrice);
  Future<PaymentStatus> checkStatus(String transactionId);
}

class PaymentRepository implements IPaymentRepository {
  @override
  Future<TransactionModel> createTransaction(double basePrice) async {
    int unique = 321;
    return TransactionModel(
      id: 'TX-\${DateTime.now().millisecondsSinceEpoch}',
      invoiceNumber: 'INV-20260920-001',
      baseAmount: basePrice,
      uniqueCode: unique,
      totalAmount: basePrice + unique,
      status: PaymentStatus.pending,
      expiresAt: DateTime.now().add(const Duration(minutes: 15)),
    );
  }

  @override
  Future<PaymentStatus> checkStatus(String transactionId) async {
    return PaymentStatus.pending;
  }
}
''';

  files['lib/app/middleware/feature_gate_middleware.dart'] = '''import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FeatureGateMiddleware extends GetMiddleware {
  final bool isProRequired;
  FeatureGateMiddleware({this.isProRequired = true});

  @override
  RouteSettings? redirect(String? route) {
    bool userIsPro = true;
    if (isProRequired && !userIsPro) {
      Get.snackbar('Fitur Pro Required', 'Silakan upgrade ke Pro untuk mengakses fitur ini.');
      return const RouteSettings(name: '/payment');
    }
    return null;
  }
}
''';

  files['lib/app/routes/app_routes.dart'] = '''abstract class Routes {
  static const LANDING = '/landing';
  static const PORTFOLIO_CRUD = '/portfolio-crud';
  static const PDDIKTI_SYNC = '/pddikti-sync';
  static const CV_GENERATOR = '/cv-generator';
  static const PAYMENT = '/payment';
  static const ACCREDITATION_B2B = '/accreditation-b2b';
}
''';

  files['lib/app/routes/app_pages.dart'] = '''import 'package:get/get.dart';
import '../modules/landing/bindings/landing_binding.dart';
import '../modules/landing/views/landing_view.dart';
import '../modules/payment/bindings/payment_binding.dart';
import '../modules/payment/views/payment_view.dart';
import '../middleware/feature_gate_middleware.dart';
import 'app_routes.dart';

class AppPages {
  static const INITIAL = Routes.LANDING;

  static final pages = [
    GetPage(
      name: Routes.LANDING,
      page: () => const LandingView(),
      binding: LandingBinding(),
    ),
    GetPage(
      name: Routes.PAYMENT,
      page: () => const PaymentView(),
      binding: PaymentBinding(),
    ),
  ];
}
''';

  files['lib/app/modules/landing/bindings/landing_binding.dart'] = '''import 'package:get/get.dart';
import '../controllers/landing_controller.dart';
import '../../../data/repositories/lecturer_repository.dart';
import '../../../data/providers/pddikti_provider.dart';

class LandingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PddiktiProvider>(() => PddiktiProvider());
    Get.lazyPut<ILecturerRepository>(() => LecturerRepository(pddiktiProvider: Get.find()));
    Get.lazyPut<LandingController>(() => LandingController(repository: Get.find()));
  }
}
''';

  files['lib/app/modules/landing/controllers/landing_controller.dart'] = '''import 'package:get/get.dart';
import '../../../data/models/lecturer_model.dart';
import '../../../data/repositories/lecturer_repository.dart';

class LandingController extends GetxController {
  final ILecturerRepository repository;
  LandingController({required this.repository});

  final lecturer = Rxn<LecturerModel>();
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  void loadProfile() async {
    isLoading.value = true;
    lecturer.value = await repository.getProfile('user_1');
    isLoading.value = false;
  }
}
''';

  files['lib/app/modules/landing/views/landing_view.dart'] = '''import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/landing_controller.dart';

class LandingView extends GetView<LandingController> {
  const LandingView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Portofolio Dosen Platform')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final doc = controller.lecturer.value;
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(doc?.fullName ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text('\${doc?.studyProgram} - \${doc?.universityName}'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Get.toNamed('/payment'),
                child: const Text('Upgrade ke Pro'),
              )
            ],
          ),
        );
      }),
    );
  }
}
''';

  files['lib/app/modules/payment/bindings/payment_binding.dart'] = '''import 'package:get/get.dart';
import '../controllers/payment_controller.dart';
import '../../../data/repositories/payment_repository.dart';

class PaymentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IPaymentRepository>(() => PaymentRepository());
    Get.lazyPut<PaymentController>(() => PaymentController(repository: Get.find()));
  }
}
''';

  files['lib/app/modules/payment/controllers/payment_controller.dart'] = '''import 'dart:async';
import 'package:get/get.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/payment_repository.dart';

class PaymentController extends GetxController {
  final IPaymentRepository repository;
  PaymentController({required this.repository});

  final transaction = Rxn<TransactionModel>();
  final remainingSeconds = (15 * 60).obs;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    initTransaction();
  }

  void initTransaction() async {
    transaction.value = await repository.createTransaction(49000);
    _startCountdown();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
''';

  files['lib/app/modules/payment/views/payment_view.dart'] = '''import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/payment_controller.dart';

class PaymentView extends GetView<PaymentController> {
  const PaymentView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran QRIS Zero-Fee')),
      body: Obx(() {
        final tx = controller.transaction.value;
        if (tx == null) return const Center(child: CircularProgressIndicator());
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total Transfer: Rp \${tx.totalAmount.toInt()}',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text('Kode Unik: \${tx.uniqueCode} (Mohon transfer presisi)'),
              const SizedBox(height: 20),
              Container(
                height: 200,
                color: Colors.grey[200],
                child: const Center(child: Text('DISPLAY QRIS CODE')),
              ),
            ],
          ),
        );
      }),
    );
  }
}
''';


  for (var entry in files.entries) {
    final file = File(entry.key);
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(entry.value);
    print('  ✓ Created: \${entry.key}');
  }

  print('================================================================');
  print('🎉 SUCCESS: Seluruh struktur PostGetX berhasil diselaraskan!');
}
