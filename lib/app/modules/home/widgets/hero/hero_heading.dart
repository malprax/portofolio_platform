import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/services/auth_service.dart';
import '../../controllers/home_controller.dart';

class HeroHeading extends GetView<HomeController> {
  const HeroHeading({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasAuth = Get.isRegistered<AuthService>();

    return Obx(
      () {
        final lecturer = hasAuth ? AuthService.to.currentLecturer.value : null;

        final displayName = (lecturer != null && lecturer.fullName.isNotEmpty)
            ? lecturer.fullName
            : (controller.profile.value?.fullName.isNotEmpty == true
                ? controller.profile.value!.fullName
                : 'Aulia Sabril');

        final displayTitle = (lecturer != null && lecturer.universityName.isNotEmpty)
            ? '${lecturer.academicRank} • ${lecturer.studyProgram}\n${lecturer.universityName}'
            : (controller.profile.value == null
                ? 'Lecturer, Software Engineer,\nand Applied Researcher'
                : '${controller.profile.value!.academicTitle},\n${controller.profile.value!.professionalTitle}');

        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Text(
                displayTitle,
                style: theme.textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
