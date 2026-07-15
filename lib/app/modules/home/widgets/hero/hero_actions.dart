import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../routes/app_routes.dart';
import '../../../../shared/widgets/app_button.dart';

class HeroActions extends StatelessWidget {
  const HeroActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        AppButton(
          label: 'View Projects',
          icon: Icons.grid_view_rounded,
          onPressed: () => Get.toNamed(AppRoutes.projects),
        ),
        AppButton(
          label: 'Professional Profile',
          icon: Icons.person_outline_rounded,
          variant: AppButtonVariant.secondary,
          onPressed: () => Get.toNamed(AppRoutes.about),
        ),
        AppButton(
          label: 'Contact / Collaborate',
          icon: Icons.mail_outline_rounded,
          variant: AppButtonVariant.ghost,
          onPressed: () => Get.toNamed(AppRoutes.contact),
        ),
      ],
    );
  }
}
