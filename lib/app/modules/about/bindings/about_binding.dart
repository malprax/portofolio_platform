import 'package:get/get.dart';
import 'package:portofolio_platform/app/modules/about/controllers/about_controller.dart';

import '../../../data/providers/academic_content_provider.dart';
import '../../../data/repositories/academic_content_repository.dart';

class AboutBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AcademicContentProvider>(AcademicContentProvider.new);
    Get.lazyPut<AcademicContentRepository>(
      () => AcademicContentRepository(
        provider: Get.find<AcademicContentProvider>(),
      ),
    );
    Get.lazyPut<AboutController>(
      () => AboutController(repository: Get.find<AcademicContentRepository>()),
    );
  }
}
