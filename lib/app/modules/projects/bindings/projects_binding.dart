import 'package:get/get.dart';
import 'package:portofolio_platform/app/data/providers/project_provider.dart';
import 'package:portofolio_platform/app/data/repositories/project_repository.dart';

import '../controllers/projects_controller.dart';

class ProjectsBinding extends Bindings {
  @override
  void dependencies() {
    /// Provider
    Get.lazyPut<ProjectProvider>(() => ProjectProvider());

    /// Repository
    Get.lazyPut<ProjectRepository>(
      () => ProjectRepository(provider: Get.find<ProjectProvider>()),
    );

    /// Controller
    Get.lazyPut<ProjectsController>(
      () => ProjectsController(repository: Get.find<ProjectRepository>()),
    );
  }
}
