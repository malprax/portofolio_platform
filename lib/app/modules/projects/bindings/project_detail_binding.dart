import 'package:get/get.dart';

import '../../../data/providers/project_provider.dart';
import '../../../data/repositories/project_repository.dart';
import '../controllers/project_detail_controller.dart';

class ProjectDetailBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ProjectProvider>()) {
      Get.lazyPut<ProjectProvider>(ProjectProvider.new, fenix: true);
    }

    if (!Get.isRegistered<ProjectRepository>()) {
      Get.lazyPut<ProjectRepository>(
        () => ProjectRepository(provider: Get.find<ProjectProvider>()),
        fenix: true,
      );
    }

    Get.lazyPut<ProjectDetailController>(
      () => ProjectDetailController(repository: Get.find<ProjectRepository>()),
      fenix: true,
    );
  }
}
