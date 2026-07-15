import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:portofolio_platform/app/modules/projects/widgets/project_experience_section.dart';

import '../../../data/models/project_model.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/layouts/page_section.dart';
import '../../../shared/layouts/portfolio_page.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../controllers/project_detail_controller.dart';
import '../widgets/project_call_to_action.dart';
import '../widgets/project_features.dart';
import '../widgets/project_gallery.dart';
import '../widgets/project_hero.dart';
import '../widgets/project_navigation.dart';
import '../widgets/project_overview.dart';
import '../widgets/project_related.dart';
import '../widgets/project_statistics_section.dart';
import '../widgets/project_technology.dart';
import '../widgets/project_timeline.dart';

class ProjectDetailView extends GetView<ProjectDetailController> {
  const ProjectDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return PortfolioPage(
      child: Obx(() {
        if (controller.isLoading.value) {
          return const _ProjectDetailLoading();
        }

        final project = controller.project.value;

        if (project == null) {
          return _ProjectDetailError(
            message: controller.errorMessage.value,
            onRetry: controller.loadProject,
          );
        }

        return _ProjectDetailContent(
          project: project,
          allProjects: controller.allProjects.toList(),
        );
      }),
    );
  }
}

class _ProjectDetailLoading extends StatelessWidget {
  const _ProjectDetailLoading();

  @override
  Widget build(BuildContext context) {
    return const PageSection(
      child: SizedBox(
        height: 420,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _ProjectDetailError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ProjectDetailError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final displayedMessage = message.trim().isEmpty
        ? 'Project could not be loaded.'
        : message;

    return PageSection(
      child: SizedBox(
        height: 420,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: AppCard(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 56,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    displayedMessage,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    alignment: WrapAlignment.center,
                    children: [
                      AppButton(
                        label: 'Try Again',
                        icon: Icons.refresh_rounded,
                        onPressed: onRetry,
                      ),
                      AppButton(
                        label: 'Back to Projects',
                        icon: Icons.arrow_back_rounded,
                        variant: AppButtonVariant.secondary,
                        onPressed: () => Get.offNamed(AppRoutes.projects),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectDetailContent extends StatelessWidget {
  final ProjectModel project;
  final List<ProjectModel> allProjects;

  const _ProjectDetailContent({
    required this.project,
    required this.allProjects,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProjectHero(project: project),
        ProjectOverview(project: project),
        ProjectGallery(project: project),
        ProjectFeatures(project: project),
        ProjectTechnology(project: project),
        ProjectExperienceSection(project: project),
        ProjectStatisticsSection(project: project),
        ProjectTimeline(project: project),
        ProjectRelated(currentProject: project, projects: allProjects),
        ProjectNavigation(currentProject: project, projects: allProjects),
        ProjectCallToAction(project: project),
      ],
    );
  }
}
