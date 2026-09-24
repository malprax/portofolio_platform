import 'package:get/get.dart';

import '../../../data/providers/academic_content_provider.dart';
import '../../../data/providers/pddikti_api_provider.dart';
import '../../../data/providers/pddikti_provider.dart';
import '../../../data/providers/project_provider.dart';
import '../../../data/repositories/academic_content_repository.dart';
import '../../../data/repositories/lecturer_repository.dart';
import '../../../data/repositories/project_repository.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProjectProvider>(ProjectProvider.new);
    Get.lazyPut<AcademicContentProvider>(AcademicContentProvider.new);
    Get.lazyPut<PddiktiProvider>(() => PddiktiProvider());
    Get.lazyPut<PddiktiApiProvider>(() => PddiktiApiProvider());

    Get.lazyPut<ProjectRepository>(
      () => ProjectRepository(provider: Get.find<ProjectProvider>()),
    );
    Get.lazyPut<AcademicContentRepository>(
      () => AcademicContentRepository(
        provider: Get.find<AcademicContentProvider>(),
      ),
    );
    Get.lazyPut<LecturerRepository>(
      () => LecturerRepositoryImpl(
        provider: Get.find<PddiktiProvider>(),
        apiProvider: Get.find<PddiktiApiProvider>(),
      ),
    );

    Get.lazyPut<HomeController>(
      () => HomeController(
        repository: Get.find<ProjectRepository>(),
        academicRepository: Get.find<AcademicContentRepository>(),
        lecturerRepository: Get.find<LecturerRepository>(),
      ),
    );
  }
}
