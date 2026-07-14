import 'package:flutter/material.dart';

import '../../../data/models/project_model.dart';
import '../../../shared/layouts/page_section.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';

class ProjectOverview extends StatelessWidget {
  final ProjectModel project;

  const ProjectOverview({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Project Overview',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Text(
              project.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = constraints.maxWidth < 900
                  ? constraints.maxWidth
                  : (constraints.maxWidth - (AppSpacing.lg * 2)) / 3;

              return Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: _OverviewCard(
                      label: 'Problem',
                      icon: Icons.report_problem_outlined,
                      description: project.problem,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _OverviewCard(
                      label: 'Solution',
                      icon: Icons.lightbulb_outline_rounded,
                      description: project.solution,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _OverviewCard(
                      label: 'Result',
                      icon: Icons.trending_up_rounded,
                      description: project.result,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final String description;

  const _OverviewCard({
    required this.label,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 30),
          const SizedBox(height: AppSpacing.lg),
          Text(label, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Text(description, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
