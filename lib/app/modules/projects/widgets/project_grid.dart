import 'package:flutter/material.dart';

import '../../../data/models/project_model.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import 'project_card/project_card.dart';

class ProjectGrid extends StatelessWidget {
  final List<ProjectModel> projects;
  final ValueChanged<ProjectModel> onProjectTap;
  final ValueChanged<ProjectModel>? onSourceTap;
  final ValueChanged<ProjectModel>? onDemoTap;

  const ProjectGrid({
    super.key,
    required this.projects,
    required this.onProjectTap,
    this.onSourceTap,
    this.onDemoTap,
  });

  @override
  Widget build(BuildContext context) {
    if (projects.isEmpty) {
      return const _EmptyProjectGrid();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = _calculateCardWidth(constraints.maxWidth);

        return Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.lg,
          children: projects.map((project) {
            final hasSource = project.githubUrl?.trim().isNotEmpty == true;

            final hasDemo = project.demoUrl?.trim().isNotEmpty == true;

            return SizedBox(
              width: cardWidth,
              child: ProjectCard(
                project: project,
                onTap: () => onProjectTap(project),
                onSourceTap: hasSource && onSourceTap != null
                    ? () => onSourceTap!(project)
                    : null,
                onDemoTap: hasDemo && onDemoTap != null
                    ? () => onDemoTap!(project)
                    : null,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  double _calculateCardWidth(double maxWidth) {
    if (maxWidth < 700) {
      return maxWidth;
    }

    if (maxWidth < 1100) {
      return (maxWidth - AppSpacing.lg) / 2;
    }

    return (maxWidth - (AppSpacing.lg * 2)) / 3;
  }
}

class _EmptyProjectGrid extends StatelessWidget {
  const _EmptyProjectGrid();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 56,
              color: AppColors.textHint,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No projects found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Try changing the search keyword or selected category.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
