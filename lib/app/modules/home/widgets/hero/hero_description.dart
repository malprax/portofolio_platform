import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/home_controller.dart';

class HeroDescription extends GetView<HomeController> {
  const HeroDescription({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Text(
          controller.profile.value?.biography.isNotEmpty == true
              ? controller.profile.value!.biography
              : 'Building impactful software, conducting applied research, and bridging academia with industry.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}
