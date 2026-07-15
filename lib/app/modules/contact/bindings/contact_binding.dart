import 'package:get/get.dart';
import 'package:portofolio_platform/app/modules/contact/controllers/contact_controller.dart';

import '../../../core/services/analytics_service.dart';
import '../../../core/services/contact_service.dart';

class ContactBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ContactService>(() => ContactService());
    Get.lazyPut<ContactController>(
      () => ContactController(
        contactService: Get.find<ContactService>(),
        analytics: Get.isRegistered<AnalyticsService>()
            ? Get.find<AnalyticsService>()
            : null,
      ),
    );
  }
}
