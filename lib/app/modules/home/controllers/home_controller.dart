import 'package:get/get.dart';

import '../../../data/models/project_model.dart';
import '../../../data/models/professional_area_model.dart';
import '../../../data/models/publication_model.dart';
import '../../../data/models/teaching_area_model.dart';
import '../../../data/models/professional_profile_model.dart';
import '../../../data/models/intellectual_property_model.dart';
import '../../../data/repositories/academic_content_repository.dart';
import '../../../data/repositories/project_repository.dart';
import '../../../core/config/site_config.dart';

class HomeController extends GetxController {
  final ProjectRepository _repository;
  final AcademicContentRepository _academicRepository;

  HomeController({
    required ProjectRepository repository,
    required AcademicContentRepository academicRepository,
  }) : _repository = repository,
       _academicRepository = academicRepository;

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

  @override
  void onInit() {
    super.onInit();
    loadContent();
  }

  Future<void> loadContent() async {
    await Future.wait([loadProjects(), loadAcademicContent()]);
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
