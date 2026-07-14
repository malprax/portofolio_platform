import 'package:get/get.dart';

import '../../../data/providers/project_provider.dart';
import '../../../data/repositories/project_repository.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProjectProvider>(ProjectProvider.new);

    Get.lazyPut<ProjectRepository>(
      () => ProjectRepository(provider: Get.find<ProjectProvider>()),
    );

    Get.lazyPut<HomeController>(
      () => HomeController(repository: Get.find<ProjectRepository>()),
    );
  }
}
