import 'package:get/get.dart';

import '../../../data/models/project_model.dart';
import '../../../data/repositories/project_repository.dart';

class ProjectsController extends GetxController {
  final ProjectRepository repository;

  ProjectsController({required this.repository});

  final projects = <ProjectModel>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadProjects();
  }

  Future<void> loadProjects() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      projects.value = await repository.getProjects();
    } catch (_) {
      projects.clear();
      errorMessage.value = 'Failed to load projects.';
    } finally {
      isLoading.value = false;
    }
  }
}
