import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/home_controller.dart';

class HeroHeading extends GetView<HomeController> {
  const HeroHeading({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(
      () => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              controller.profile.value?.fullName.isNotEmpty == true
                  ? controller.profile.value!.fullName
                  : 'Aulia Sabril',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              controller.profile.value == null
                  ? 'Lecturer, Software Engineer,\nand Applied Researcher'
                  : '${controller.profile.value!.academicTitle},\n${controller.profile.value!.professionalTitle}',
              style: theme.textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
