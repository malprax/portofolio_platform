import 'package:get/get.dart';
import '../../../data/providers/pddikti_api_provider.dart';
import '../../../data/providers/pddikti_provider.dart';
import '../../../data/repositories/lecturer_repository.dart';
import '../controllers/profile_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<LecturerRepository>()) {
      Get.lazyPut<LecturerRepository>(
        () => LecturerRepositoryImpl(
          provider: PddiktiProvider(),
          apiProvider: PddiktiApiProvider(),
        ),
      );
    }
    Get.lazyPut<ProfileController>(
      () => ProfileController(
        lecturerRepository: Get.isRegistered<LecturerRepository>()
            ? Get.find<LecturerRepository>()
            : null,
      ),
    );
  }
}
