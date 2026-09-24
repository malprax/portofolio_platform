import 'package:get/get.dart';
import '../../../data/providers/pddikti_api_provider.dart';
import '../../../data/providers/pddikti_provider.dart';
import '../../../data/repositories/lecturer_repository.dart';
import '../../../data/repositories/tri_dharma_repository.dart';
import '../controllers/cv_generator_controller.dart';

class CvGeneratorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ITriDharmaRepository>(() => TriDharmaRepository());

    if (!Get.isRegistered<LecturerRepository>()) {
      Get.lazyPut<LecturerRepository>(
        () => LecturerRepositoryImpl(
          provider: PddiktiProvider(),
          apiProvider: PddiktiApiProvider(),
        ),
      );
    }

    Get.lazyPut<CvGeneratorController>(
      () => CvGeneratorController(
        repository: Get.find<ITriDharmaRepository>(),
        lecturerRepository: Get.find<LecturerRepository>(),
      ),
    );
  }
}
