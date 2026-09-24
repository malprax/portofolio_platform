import 'package:get/get.dart';
import '../../../data/models/transaction_model.dart';
import '../../../routes/app_routes.dart';

class LandingController extends GetxController {
  final title = 'Platform Portofolio Dosen Indonesia'.obs;
  final selectedTier = PricingTier.yuniorPro.obs;

  void selectTierAndOrder(PricingTier tier) {
    selectedTier.value = tier;
    Get.toNamed(AppRoutes.payment, arguments: {'tier': tier});
  }

  void goToLivePortfolio() {
    Get.toNamed(AppRoutes.home);
  }
}
