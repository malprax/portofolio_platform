import 'package:get/get.dart';
import '../../../data/providers/pddikti_provider.dart';
import '../../../data/repositories/accreditation_repository.dart';
import '../controllers/accreditation_b2b_controller.dart';

class AccreditationB2bBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PddiktiProvider>(() => PddiktiProvider());
    Get.lazyPut<AccreditationRepository>(
      () => AccreditationRepositoryImpl(provider: Get.find<PddiktiProvider>()),
    );
    Get.lazyPut<AccreditationB2bController>(
      () => AccreditationB2bController(repository: Get.find<AccreditationRepository>()),
    );
  }
}
