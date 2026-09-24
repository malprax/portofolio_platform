import 'package:get/get.dart';
import '../../../data/providers/pddikti_api_provider.dart';
import '../../../data/providers/pddikti_provider.dart';
import '../../../data/repositories/lecturer_repository.dart';
import '../controllers/pddikti_sync_controller.dart';

class PddiktiSyncBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PddiktiProvider>(() => PddiktiProvider());
    Get.lazyPut<PddiktiApiProvider>(() => PddiktiApiProvider());
    Get.lazyPut<LecturerRepository>(
      () => LecturerRepositoryImpl(
        provider: Get.find<PddiktiProvider>(),
        apiProvider: Get.find<PddiktiApiProvider>(),
      ),
    );
    Get.lazyPut<PddiktiSyncController>(
      () => PddiktiSyncController(repository: Get.find<LecturerRepository>()),
    );
  }
}
