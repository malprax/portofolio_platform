import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/widgets/app_logo.dart';
import '../controllers/logo_export_controller.dart';

class LogoExportView extends GetView<LogoExportController> {
  const LogoExportView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF070B14),
      body: Center(child: AppLogo(size: 512)),
    );
  }
}
