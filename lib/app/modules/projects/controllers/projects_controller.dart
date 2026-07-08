import 'package:get/get.dart';

import '../../../data/models/project_model.dart';
import '../../../data/repositories/project_repository.dart';

class ProjectsController extends GetxController {
  final ProjectRepository repository;

  ProjectsController({required this.repository});

  final projects = <ProjectModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadProjects();
  }

  Future<void> loadProjects() async {
    projects.value = await repository.getProjects();
  }
}
