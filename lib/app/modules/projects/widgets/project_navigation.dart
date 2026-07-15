import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/project_detail_controller.dart';

import '../../../data/models/project_model.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/layouts/page_section.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';

class ProjectNavigation extends StatelessWidget {
  final ProjectModel currentProject;
  final List<ProjectModel> projects;

  const ProjectNavigation({
    super.key,
    required this.currentProject,
    required this.projects,
  });

  @override
  Widget build(BuildContext context) {
    if (projects.length <= 1) {
      return const SizedBox.shrink();
    }

    final currentIndex = projects.indexWhere(
      (project) => project.slug == currentProject.slug,
    );

    if (currentIndex == -1) {
      return const SizedBox.shrink();
    }

    final previousProject = currentIndex > 0
        ? projects[currentIndex - 1]
        : null;

    final nextProject = currentIndex < projects.length - 1
        ? projects[currentIndex + 1]
        : null;

    if (previousProject == null && nextProject == null) {
      return const SizedBox.shrink();
    }

    return PageSection(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 760;

          if (isMobile) {
            return Column(
              children: [
                if (previousProject != null)
                  _NavigationCard(
                    project: previousProject,
                    direction: _NavigationDirection.previous,
                  ),
                if (previousProject != null && nextProject != null)
                  const SizedBox(height: AppSpacing.lg),
                if (nextProject != null)
                  _NavigationCard(
                    project: nextProject,
                    direction: _NavigationDirection.next,
                  ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(
                child: previousProject == null
                    ? const SizedBox.shrink()
                    : _NavigationCard(
                        project: previousProject,
                        direction: _NavigationDirection.previous,
                      ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: nextProject == null
                    ? const SizedBox.shrink()
                    : _NavigationCard(
                        project: nextProject,
                        direction: _NavigationDirection.next,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

enum _NavigationDirection { previous, next }

class _NavigationCard extends StatefulWidget {
  final ProjectModel project;
  final _NavigationDirection direction;

  const _NavigationCard({required this.project, required this.direction});

  @override
  State<_NavigationCard> createState() => _NavigationCardState();
}

class _NavigationCardState extends State<_NavigationCard> {
  bool _hovered = false;

  bool get isPrevious {
    return widget.direction == _NavigationDirection.previous;
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.012 : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: AppCard(
          onTap: () async {
            final targetRoute = AppRoutes.projectDetailFor(project.slug);

            await Get.offNamed(targetRoute, preventDuplicates: false);

            if (Get.isRegistered<ProjectDetailController>()) {
              await Get.find<ProjectDetailController>().loadProject();
            }
          },
          child: Row(
            textDirection: isPrevious ? TextDirection.ltr : TextDirection.rtl,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _hovered
                      ? AppColors.primary.withValues(alpha: .16)
                      : AppColors.surfaceSoft,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _hovered ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Icon(
                  isPrevious
                      ? Icons.arrow_back_rounded
                      : Icons.arrow_forward_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: isPrevious
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.end,
                  children: [
                    Text(
                      isPrevious ? 'Previous Project' : 'Next Project',
                      textAlign: isPrevious ? TextAlign.left : TextAlign.right,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: .5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      project.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: isPrevious ? TextAlign.left : TextAlign.right,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      project.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: isPrevious ? TextAlign.left : TextAlign.right,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
