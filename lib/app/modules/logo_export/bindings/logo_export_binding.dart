import 'package:get/get.dart';
import '../controllers/logo_export_controller.dart';

class LogoExportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LogoExportController>(() => LogoExportController());
  }
}
