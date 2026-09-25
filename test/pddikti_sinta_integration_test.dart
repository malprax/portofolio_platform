import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:portofolio_platform/app/core/services/auth_service.dart';
import 'package:portofolio_platform/app/data/models/academic_metadata_model.dart';
import 'package:portofolio_platform/app/data/providers/academic_content_provider.dart';
import 'package:portofolio_platform/app/data/providers/pddikti_api_provider.dart';
import 'package:portofolio_platform/app/data/providers/pddikti_provider.dart';
import 'package:portofolio_platform/app/data/providers/project_provider.dart';
import 'package:portofolio_platform/app/data/repositories/academic_content_repository.dart';
import 'package:portofolio_platform/app/data/repositories/lecturer_repository.dart';
import 'package:portofolio_platform/app/data/repositories/project_repository.dart';
import 'package:portofolio_platform/app/data/providers/local_storage_provider.dart';
import 'package:portofolio_platform/app/middleware/feature_gate_middleware.dart';
import 'package:portofolio_platform/app/modules/home/controllers/home_controller.dart';
import 'package:portofolio_platform/app/modules/profile/controllers/profile_controller.dart';

void main() {
  group('PDDikti & SINTA 4-Category Metadata Integration', () {
    test('AcademicMetadataModel serializes and computes counters correctly', () {
      final model = AcademicMetadataModel(
        nidn: '0926048503',
        sintaId: '6763650',
        fullName: 'Aulia Sabril, S.T., M.T.',
        researches: [
          ResearchMetadata(
            id: 'r1',
            title: 'Swarm Drone AI',
            grantScheme: 'Matching Fund',
            year: 2026,
            role: 'Ketua',
            fundingAmount: 150000000,
          ),
        ],
        communityServices: [
          CommunityServiceMetadata(
            id: 'p1',
            title: 'Digitalisasi UMKM',
            partnerLocation: 'Desa Sukamaju',
            year: 2026,
          ),
        ],
        publications: [
          PublicationMetadata(
            id: 'pub1',
            title: 'Deep Learning on Edge',
            journalOrConference: 'IEEE Access',
            citationCount: 15,
            indexingSource: 'Scopus Q2',
          ),
          PublicationMetadata(
            id: 'pub2',
            title: 'Cross-Platform Mobile',
            journalOrConference: 'JTIIK',
            citationCount: 5,
            indexingSource: 'SINTA 2',
          ),
        ],
        iprs: [
          IprMetadata(
            id: 'ipr1',
            title: 'PosGetX Engine',
            registrationNumber: 'EC002026001',
            iprType: 'Hak Cipta',
            year: 2026,
          ),
        ],
      );

      expect(model.totalItems, 5);
      expect(model.totalCitations, 20);

      final json = model.toJson();
      final revived = AcademicMetadataModel.fromJson(json);

      expect(revived.nidn, '0926048503');
      expect(revived.researches.length, 1);
      expect(revived.communityServices.length, 1);
      expect(revived.publications.length, 2);
      expect(revived.iprs.length, 1);
      expect(revived.totalCitations, 20);
    });

    test('AcademicMetadataModel serializes teaching histories and profile correctly', () {
      final model = AcademicMetadataModel(
        nidn: '0926048503',
        sintaId: '6763650',
        fullName: 'Aulia Sabril, S.T., M.T.',
        profile: LecturerPddiktiProfile(
          nidn: '0926048503',
          sintaId: '6763650',
          fullName: 'Aulia Sabril, S.T., M.T.',
          universityName: 'Universitas Negeri Makassar',
          studyProgram: 'Pendidikan Vokasional Mekatronika',
        ),
        teachingHistories: [
          TeachingHistoryMetadata(
            id: 'tch1',
            semester: '2024/2025 Ganjil',
            courseCode: 'TRPL3204',
            courseName: 'Pemrograman Perangkat Bergerak',
            className: 'TRPL 5A',
            creditHours: 4,
          ),
        ],
        researches: [],
        communityServices: [],
        publications: [],
        iprs: [],
      );

      expect(model.totalTeachingCourses, 1);
      expect(model.totalTeachingHours, 4);
      expect(model.profile?.universityName, 'Universitas Negeri Makassar');

      final json = model.toJson();
      final revived = AcademicMetadataModel.fromJson(json);

      expect(revived.totalTeachingCourses, 1);
      expect(revived.totalTeachingHours, 4);
      expect(revived.profile?.studyProgram, 'Pendidikan Vokasional Mekatronika');
    });

    test('LecturerRepository aggregates all 4 categories and teaching history via PddiktiApiProvider', () async {
      final repository = LecturerRepositoryImpl(
        provider: PddiktiProvider(),
        apiProvider: PddiktiApiProvider(),
      );

      final metadata = await repository.fetchTridharmaMetadata('0926048503', '6763650');

      expect(metadata.nidn, '0926048503');
      expect(metadata.sintaId, '6763650');
      expect(metadata.researches.length, 6);
      expect(metadata.communityServices.length, 6);
      expect(metadata.publications.length, 14);
      expect(metadata.iprs.length, 24);
      expect(metadata.teachingHistories.length, 136);
      expect(metadata.profile, isNotNull);
      expect(metadata.profile?.universityName, 'Universitas Negeri Makassar');
      expect(metadata.profile?.educationHistory.length, 2);
      expect(metadata.profile?.educationHistory[0], contains('Universitas Hasanuddin'));
      expect(metadata.profile?.educationHistory[1], contains('Universitas Hasanuddin'));
      expect(metadata.totalCitations, greaterThan(0));
      expect(metadata.lastSyncedAt, isNotNull);
    });

    test('HomeController loads data and updates lastSyncedTime', () async {
      final repository = LecturerRepositoryImpl(
        provider: PddiktiProvider(),
        apiProvider: PddiktiApiProvider(),
      );

      final controller = HomeController(
        repository: ProjectRepository(provider: ProjectProvider()),
        academicRepository: AcademicContentRepository(provider: AcademicContentProvider()),
        lecturerRepository: repository,
      );

      expect(controller.pddiktiMetadata.value, isNull);
      expect(controller.lastSyncedTime.value, isNull);

      await controller.loadPddiktiData();

      expect(controller.pddiktiMetadata.value, isNotNull);
      expect(controller.pddiktiMetadata.value!.teachingHistories, isNotEmpty);
      expect(controller.pddiktiMetadata.value!.profile?.fullName, 'Aulia Sabril, S.T., M.T.');
      expect(controller.lastSyncedTime.value, isNotNull);
    });

    test(
      'ProfileController starts with empty form and populates all fields upon single sync and save button',
      () async {
      Get.testMode = true;
      Get.put<AuthService>(AuthService());

      final repository = LecturerRepositoryImpl(
        provider: PddiktiProvider(),
        apiProvider: PddiktiApiProvider(),
      );

      final profileController = ProfileController(lecturerRepository: repository);

      // 1. Verifikasi SEMUA FORM KOSONG saat awal
      expect(profileController.nidnController.text, isEmpty);
      expect(profileController.fullNameController.text, isEmpty);
      expect(profileController.universityController.text, isEmpty);
      expect(profileController.facultyController.text, isEmpty);
      expect(profileController.studyProgramController.text, isEmpty);
      expect(profileController.academicRankController.text, isEmpty);

      // 2. Input NIDN Dosen di kotak paling atas
      profileController.nidnController.text = '0926048503';

      // 3. Tekan tombol satu-satunya: Simpan dan Sinkronkan
      await profileController.syncAndSaveProfile();

      // 4. Verifikasi seluruh kotak terisi otomatis dari data sinkronisasi pangkalan data
      expect(profileController.fullNameController.text, 'Aulia Sabril, S.T., M.T.');
      expect(profileController.universityController.text, 'Universitas Negeri Makassar');
      expect(profileController.studyProgramController.text, anyOf('Teknik Elektronika', 'Pendidikan Vokasional Mekatronika'));
      expect(profileController.academicRankController.text, anyOf('Lektor', 'Asisten Ahli'));
      expect(profileController.emailController.text, 'aulia.sabril@unm.ac.id');
      expect(profileController.lastSyncedTime.value, isNotNull);
      expect(profileController.isSyncingPddikti.value, isFalse);

      // 5. Verifikasi tersimpan di AuthService
      expect(AuthService.to.currentLecturer.value.nidn, '0926048503');
      expect(AuthService.to.currentLecturer.value.universityName, 'Universitas Negeri Makassar');
      expect(AuthService.to.currentLecturer.value.fullName, 'Aulia Sabril, S.T., M.T.');

      // 6. Ganti NIDN ke Dosen Lain (misal 0015098202 - Prof. Budi Santoso, UI)
      profileController.nidnController.text = '0015098202';
      await profileController.syncAndSaveProfile();

      // 7. Verifikasi SEMUA DATA BERGANTI KE DOSEN TERSEBUT (Tidak lagi Aulia Sabril / UNM)
      expect(profileController.fullNameController.text, isNot('Aulia Sabril, S.T., M.T.'));
      expect(profileController.universityController.text, isNot('Universitas Negeri Makassar'));
      expect(profileController.fullNameController.text, anyOf(contains('Riska Ekawita'), contains('Budi Santoso')));
      expect(profileController.universityController.text, anyOf(contains('Universitas Bengkulu'), contains('Universitas Indonesia')));

      // 8. Verifikasi Tridharma juga berganti ke data dosen tersebut
      final tridharma = await repository.fetchTridharmaMetadata('0015098202', '5972140');
      expect(tridharma.fullName, anyOf(contains('Riska Ekawita'), contains('Budi Santoso')));
      expect(tridharma.teachingHistories, isNotEmpty);
      expect(tridharma.researches, isNotEmpty);

      Get.reset();
    }, timeout: const Timeout(Duration(minutes: 2)));

    test('Auth Guard FeatureGateMiddleware requires login before accessing profile', () {
      Get.testMode = true;
      Get.put<AuthService>(AuthService());

      final middleware = FeatureGateMiddleware(requireLogin: true);

      // 1. Saat belum login, harus di-redirect ke login
      AuthService.to.isLoggedIn.value = false;
      final redirectUnauth = middleware.redirect('/profile');
      expect(redirectUnauth?.name, '/login');

      // 2. Saat sudah login, diizinkan lewat (redirect null)
      AuthService.to.isLoggedIn.value = true;
      final redirectAuth = middleware.redirect('/profile');
      expect(redirectAuth, isNull);

      Get.reset();
    });

    test('HomeController pagination resets to page 1 on tab change and sets page', () {
      final controller = HomeController(
        repository: ProjectRepository(provider: ProjectProvider()),
        academicRepository: AcademicContentRepository(provider: AcademicContentProvider()),
      );

      expect(controller.pddiktiCurrentPage.value, 1);
      controller.setPddiktiPage(3);
      expect(controller.pddiktiCurrentPage.value, 3);

      // Ganti tab Tridharma harus me-reset halaman ke 1
      controller.setPddiktiTab(2);
      expect(controller.selectedPddiktiTab.value, 2);
      expect(controller.pddiktiCurrentPage.value, 1);
    });

    test('LocalStorageProvider offline caching and mergeWithSmartDiff prevent duplicate overwrite', () async {
      final storage = LocalStorageProvider();

      final modelA = AcademicMetadataModel(
        nidn: '0926048503',
        sintaId: '6763650',
        fullName: 'Aulia Sabril, S.T., M.T.',
        researches: [
          ResearchMetadata(id: 'r1', title: 'Riset A', grantScheme: 'BIMA', year: 2025, role: 'Ketua'),
        ],
        communityServices: [],
        publications: [],
        iprs: [],
      );

      await storage.saveTridharmaMetadata(modelA);
      final loaded = await storage.loadTridharmaMetadata('0926048503');
      expect(loaded, isNotNull);
      expect(loaded!.researches.length, 1);
      expect(loaded.researches.first.title, 'Riset A');

      // Model B memiliki Riset A yang sama persis + Riset B baru
      final modelB = AcademicMetadataModel(
        nidn: '0926048503',
        sintaId: '6763650',
        fullName: 'Aulia Sabril, S.T., M.T.',
        researches: [
          ResearchMetadata(id: 'r1', title: 'Riset A', grantScheme: 'BIMA', year: 2025, role: 'Ketua'),
          ResearchMetadata(id: 'r2', title: 'Riset B Baru', grantScheme: 'PDDikti', year: 2026, role: 'Ketua'),
        ],
        communityServices: [],
        publications: [],
        iprs: [],
      );

      final merged = storage.mergeWithSmartDiff(cached: modelA, fresh: modelB);
      // Riset A tidak diduplikasi, total riset menjadi 2 (bukan 3)
      expect(merged.researches.length, 2);
    });

    test('ProfileController allows arbitrary trial NIDN and custom user input without failing', () async {
      Get.testMode = true;
      Get.put<AuthService>(AuthService());

      final repository = LecturerRepositoryImpl(
        provider: PddiktiProvider(),
        apiProvider: PddiktiApiProvider(),
      );

      final profileController = ProfileController(lecturerRepository: repository);

      // 1. Masukkan NIDN uji coba sembarang (misal: "12345") dengan nama & kampus custom
      profileController.nidnController.text = '12345';
      profileController.fullNameController.text = 'Dosen Percobaan Mandiri, S.Kom., M.T.';
      profileController.universityController.text = 'Institut Teknologi Nusantara';

      // 2. Klik simpan dan sinkronkan
      await profileController.syncAndSaveProfile();

      // 3. Verifikasi tersimpan dan form tidak crash/error
      expect(profileController.nidnController.text, '12345');
      expect(profileController.fullNameController.text, 'Dosen Percobaan Mandiri, S.Kom., M.T.');
      expect(profileController.universityController.text, 'Institut Teknologi Nusantara');
      expect(AuthService.to.currentLecturer.value.nidn, '12345');
      expect(AuthService.to.currentLecturer.value.fullName, 'Dosen Percobaan Mandiri, S.Kom., M.T.');
      expect(AuthService.to.currentLecturer.value.universityName, 'Institut Teknologi Nusantara');

      // 4. Verifikasi Tridharma untuk NIDN trial juga otomatis ada (tidak kosong / tidak freeze)
      final meta = await repository.fetchTridharmaMetadata('12345');
      expect(meta.researches, isNotEmpty);
      expect(meta.teachingHistories, isNotEmpty);
      expect(meta.communityServices, isNotEmpty);
      expect(meta.publications, isNotEmpty);
      expect(meta.iprs, isNotEmpty);

      // 5. Uji tombol Simpan Perubahan Profil mandiri
      profileController.fullNameController.text = 'Prof. Dr. Ir. Uji Coba, M.Eng.';
      profileController.saveProfile();
      expect(AuthService.to.currentLecturer.value.fullName, 'Prof. Dr. Ir. Uji Coba, M.Eng.');

      Get.reset();
    });

    test('LecturerRepository accurately resolves NIDN 0924058601 with real name Ir. Sugiarto Cokrowibowo, S.Kom., M.T. and ordered education history', () async {
      final repository = LecturerRepositoryImpl(
        provider: PddiktiProvider(),
        apiProvider: PddiktiApiProvider(),
      );

      final metadata = await repository.fetchTridharmaMetadata('0924058601');

      expect(metadata.nidn, '0924058601');
      expect(metadata.fullName, contains('Sugiarto Cokrowibowo'));
      expect(metadata.fullName, isNot(contains('Dosen Portofolio')));
      expect(metadata.fullName, contains('Ir.'));
      expect(metadata.fullName, contains('S.Kom.'));
      expect(metadata.fullName, contains('M.T.'));
      expect(metadata.profile?.universityName, contains('Sulawesi Barat'));

      final edu = metadata.profile?.educationHistory ?? [];
      expect(edu, isNotEmpty);
      expect(edu[0], contains('S1'));
      expect(edu[1], contains('S2'));
    });

    test('LecturerRepository accurately resolves NIDN 0914018301 with real name Asran, S.T., M.T. at Universitas Dipa Makassar', () async {
      final repository = LecturerRepositoryImpl(
        provider: PddiktiProvider(),
        apiProvider: PddiktiApiProvider(),
      );

      final metadata = await repository.fetchTridharmaMetadata('0914018301');

      expect(metadata.nidn, '0914018301');
      expect(metadata.fullName, contains('Asran'));
      expect(metadata.fullName, isNot(contains('Dosen Portofolio')));
      expect(metadata.fullName, isNot(contains('Dosen Terdaftar')));
      expect(metadata.profile?.universityName, contains('Universitas Dipa Makassar'));
      expect(metadata.profile?.studyProgram, 'Teknik Informatika');

      final edu = metadata.profile?.educationHistory ?? [];
      expect(edu, isNotEmpty);
      expect(edu.any((e) => e.contains('Hasanuddin')), isTrue);
    });
  });
}
