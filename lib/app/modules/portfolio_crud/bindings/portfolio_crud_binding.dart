import 'package:get/get.dart';
import '../../../data/providers/media_storage_provider.dart';
import '../../../data/repositories/tri_dharma_repository.dart';
import '../controllers/portfolio_crud_controller.dart';

class PortfolioCrudBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MediaStorageProvider>(() => MediaStorageProvider());
    Get.lazyPut<ITriDharmaRepository>(() => TriDharmaRepository());
    Get.lazyPut<PortfolioCrudController>(
      () => PortfolioCrudController(
        repository: Get.find<ITriDharmaRepository>(),
        mediaProvider: Get.find<MediaStorageProvider>(),
      ),
    );
  }
}
