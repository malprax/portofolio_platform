import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/landing_controller.dart';

class LandingView extends GetView<LandingController> {
  const LandingView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Obx(() => Text(controller.title.value))),
      body: Center(
        child: ElevatedButton(
          onPressed: () => Get.toNamed('/payment'),
          child: const Text('Upgrade ke PRO (Zero-Fee QRIS)'),
        ),
      ),
    );
  }
}
