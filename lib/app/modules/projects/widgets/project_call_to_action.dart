import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/project_model.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/layouts/page_section.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';

class ProjectCallToAction extends StatelessWidget {
  final ProjectModel project;

  const ProjectCallToAction({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return PageSection(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.xxl),
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft.withValues(alpha: .85),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: .08),
              blurRadius: 36,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: .12),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: .25),
                ),
              ),
              child: const Icon(
                Icons.rocket_launch_outlined,
                color: AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Need a platform like ${project.title}?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Text(
                'Let’s discuss your requirements and build a scalable, maintainable, and production-ready solution for your organization.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              alignment: WrapAlignment.center,
              children: [
                AppButton(
                  label: 'Start a Project',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () => Get.toNamed(AppRoutes.contact),
                ),
                AppButton(
                  label: 'Explore Projects',
                  icon: Icons.grid_view_rounded,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => Get.toNamed(AppRoutes.projects),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
