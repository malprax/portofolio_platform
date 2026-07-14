import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_links.dart';
import '../../../../core/services/url_launcher_service.dart';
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
          label: 'Explore Projects',
          icon: Icons.grid_view_rounded,
          onPressed: () => Get.toNamed(AppRoutes.projects),
        ),
        AppButton(
          label: 'Download CV',
          icon: Icons.download_rounded,
          variant: AppButtonVariant.secondary,
          onPressed: () => _openCv(context),
        ),
        AppButton(
          label: 'Contact Me',
          icon: Icons.mail_outline_rounded,
          variant: AppButtonVariant.ghost,
          onPressed: () => Get.toNamed(AppRoutes.contact),
        ),
      ],
    );
  }

  Future<void> _openCv(BuildContext context) async {
    final opened = await UrlLauncherService.openCv(AppLinks.cv);

    if (!opened && context.mounted) {
      _showError(
        context,
        'CV belum tersedia atau tautannya belum dikonfigurasi.',
      );
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }
}
