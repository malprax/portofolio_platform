import 'package:get/get.dart';

import '../../../data/models/project_model.dart';
import '../../../data/repositories/project_repository.dart';

class ProjectDetailController extends GetxController {
  final ProjectRepository repository;

  ProjectDetailController({required this.repository});

  final project = Rxn<ProjectModel>();
  final allProjects = <ProjectModel>[].obs;

  final isLoading = true.obs;
  final errorMessage = ''.obs;

  String get slug => Get.parameters['slug'] ?? '';

  @override
  void onInit() {
    super.onInit();
    loadProject();
  }

  Future<void> loadProject() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      project.value = null;

      final normalizedSlug = slug.trim();

      if (normalizedSlug.isEmpty) {
        errorMessage.value = 'Project slug is missing.';
        return;
      }

      final projects = await repository.getProjects();

      allProjects.assignAll(projects);

      ProjectModel? selectedProject;

      for (final item in projects) {
        if (item.slug == normalizedSlug) {
          selectedProject = item;
          break;
        }
      }

      if (selectedProject == null) {
        errorMessage.value = 'Project not found.';
        return;
      }

      project.value = selectedProject;
    } catch (_) {
      errorMessage.value = 'Failed to load project.';
      project.value = null;
    } finally {
      isLoading.value = false;
    }
  }
}
