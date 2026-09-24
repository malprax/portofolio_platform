import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/academic_metadata_model.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/professional_area_model.dart';
import '../../../data/models/publication_model.dart';
import '../../../data/models/teaching_area_model.dart';
import '../../../data/models/professional_profile_model.dart';
import '../../../data/models/intellectual_property_model.dart';
import '../../../data/repositories/academic_content_repository.dart';
import '../../../data/repositories/lecturer_repository.dart';
import '../../../data/repositories/project_repository.dart';
import '../../../core/config/site_config.dart';
import '../../../core/services/auth_service.dart';

class HomeController extends GetxController {
  final ProjectRepository _repository;
  final AcademicContentRepository _academicRepository;
  final LecturerRepository? _lecturerRepository;

  HomeController({
    required ProjectRepository repository,
    required AcademicContentRepository academicRepository,
    LecturerRepository? lecturerRepository,
  }) : _repository = repository,
       _academicRepository = academicRepository,
       _lecturerRepository = lecturerRepository;

  final projects = <ProjectModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final academicErrorMessage = ''.obs;
  final isAcademicLoading = false.obs;
  final profile = Rxn<ProfessionalProfileModel>();
  final professionalAreas = <ProfessionalAreaModel>[].obs;
  final publications = <PublicationModel>[].obs;
  final teachingAreas = <TeachingAreaModel>[].obs;
  final intellectualProperty = <IntellectualPropertyModel>[].obs;

  final pddiktiMetadata = Rxn<AcademicMetadataModel>();
  final selectedPddiktiTab = 0.obs; // 0: Mengajar, 1: Penelitian, 2: Pengabdian, 3: Publikasi, 4: HKI
  final pddiktiCurrentPage = 1.obs;
  static const int pddiktiPageSize = 10;
  final isSyncingPddikti = false.obs;
  final lastSyncedTime = Rxn<DateTime>();

  @override
  void onInit() {
    super.onInit();
    loadContent();
  }

  void setPddiktiTab(int index) {
    selectedPddiktiTab.value = index;
    pddiktiCurrentPage.value = 1;
  }

  void setPddiktiPage(int page) {
    pddiktiCurrentPage.value = page;
  }

  Future<void> loadContent() async {
    await Future.wait([
      loadProjects(),
      loadAcademicContent(),
      loadPddiktiData(),
    ]);
  }

  Future<void> loadPddiktiData() async {
    try {
      final repo = _lecturerRepository ??
          (Get.isRegistered<LecturerRepository>()
              ? Get.find<LecturerRepository>()
              : null);
      if (repo != null) {
        final nidn = (Get.isRegistered<AuthService>() && AuthService.to.currentLecturer.value.nidn.isNotEmpty)
            ? AuthService.to.currentLecturer.value.nidn
            : '0926048503';

        // 1. Muat langsung dari cache lokal (Hive/Lokal) untuk fast load & offline
        final cached = await repo.getCachedMetadata(nidn);
        if (cached != null && !cached.fullName.contains('Dosen Portofolio')) {
          pddiktiMetadata.value = cached;
          lastSyncedTime.value = cached.lastSyncedAt ?? DateTime.now();
        }

        // 2. Tarik update dan simpan dengan Smart Diff
        final data = await repo.fetchTridharmaMetadata(nidn, '6763650');
        pddiktiMetadata.value = data;
        lastSyncedTime.value = data.lastSyncedAt ?? DateTime.now();
      }
    } catch (_) {}
  }

  Future<void> syncPddiktiDatabase() async {
    try {
      isSyncingPddikti.value = true;
      final repo = _lecturerRepository ??
          (Get.isRegistered<LecturerRepository>()
              ? Get.find<LecturerRepository>()
              : null);
      if (repo != null) {
        final nidn = (Get.isRegistered<AuthService>() && AuthService.to.currentLecturer.value.nidn.isNotEmpty)
            ? AuthService.to.currentLecturer.value.nidn
            : '0926048503';
        final data = await repo.fetchTridharmaMetadata(nidn, '6763650');
        pddiktiMetadata.value = data;
        lastSyncedTime.value = DateTime.now();
        if (_canShowSnackbar) {
          Get.snackbar(
            'Pangkalan Data Disinkronkan',
            'Data resmi PDDikti Kemdikbud & SINTA berhasil diperbarui.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF0E1526),
            colorText: Colors.greenAccent,
            icon: const Icon(Icons.check_circle_rounded, color: Colors.greenAccent),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 4),
          );
        }
      }
    } catch (_) {
      if (_canShowSnackbar) {
        Get.snackbar(
          'Gagal Sinkronisasi',
          'Terjadi kendala saat menghubungkan ke server PDDikti.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF0E1526),
          colorText: Colors.redAccent,
          icon: const Icon(Icons.error_outline_rounded, color: Colors.redAccent),
          margin: const EdgeInsets.all(16),
        );
      }
    } finally {
      isSyncingPddikti.value = false;
    }
  }

  bool get _canShowSnackbar {
    try {
      return WidgetsBinding.instance.lifecycleState != null && Get.key.currentState != null;
    } catch (_) {
      return false;
    }
  }

  Future<void> loadAcademicContent() async {
    isAcademicLoading.value = true;
    academicErrorMessage.value = '';
    try {
      final results = await Future.wait<dynamic>([
        _academicRepository.getProfile(),
        _academicRepository.getResearchAreas(),
        _academicRepository.getPublications(),
        _academicRepository.getTeaching(),
        _academicRepository.getIntellectualProperty(),
      ]);
      profile.value = results[0] as ProfessionalProfileModel;
      professionalAreas.assignAll(results[1] as List<ProfessionalAreaModel>);
      publications.assignAll(results[2] as List<PublicationModel>);
      teachingAreas.assignAll(results[3] as List<TeachingAreaModel>);
      intellectualProperty.assignAll(
        results[4] as List<IntellectualPropertyModel>,
      );
    } catch (_) {
      academicErrorMessage.value =
          'Academic content is temporarily unavailable.';
    } finally {
      isAcademicLoading.value = false;
    }
  }

  Future<void> loadProjects() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _repository.getProjects();

      projects.assignAll(result);
    } catch (_) {
      projects.clear();
      errorMessage.value = 'Failed to load portfolio projects.';
    } finally {
      isLoading.value = false;
    }
  }

  List<ProjectModel> get featuredProjects {
    return projects.where((project) => project.featured).toList();
  }

  List<ProjectModel> get latestProjects {
    final result = projects.toList()
      ..sort((first, second) => second.year.compareTo(first.year));

    return result.take(6).toList();
  }

  List<ProjectModel> get currentWorkProjects {
    final featured = featuredProjects;

    if (featured.isNotEmpty) {
      return featured.take(3).toList();
    }

    return latestProjects.take(3).toList();
  }

  int get projectCount => projects.length;

  int get technologyCount => projects
      .expand((project) => project.technologies)
      .map((technology) => technology.trim().toLowerCase())
      .where((technology) => technology.isNotEmpty)
      .toSet()
      .length;

  int get researchProjectCount => projects.where((project) {
    final classification = '${project.category} ${project.type}'.toLowerCase();
    return classification.contains('research');
  }).length;

  int get yearsOfExperience => DateTime.now().year - SiteConfig.careerStartYear;
}
