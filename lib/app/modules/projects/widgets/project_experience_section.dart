import 'package:flutter/material.dart';

import '../../../data/models/project_model.dart';
import '../../../shared/layouts/page_section.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';

class ProjectExperienceSection extends StatelessWidget {
  final ProjectModel project;

  const ProjectExperienceSection({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    if (!project.hasExperienceContent &&
        project.type.trim().isEmpty &&
        project.client.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Project Experience',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Text(
              'A public case-study summary of my role, the main development challenges, and the lessons gained from the project.',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          if (project.type.trim().isNotEmpty ||
              project.client.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                if (project.type.trim().isNotEmpty)
                  _ProjectMeta(
                    icon: Icons.category_outlined,
                    label: 'Project Type',
                    value: project.type,
                  ),
                if (project.client.trim().isNotEmpty)
                  _ProjectMeta(
                    icon: Icons.business_center_outlined,
                    label: 'Context',
                    value: project.client,
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.xxl),
          LayoutBuilder(
            builder: (context, constraints) {
              final cards = <Widget>[
                if (project.myRole.isNotEmpty)
                  _ExperienceCard(
                    icon: Icons.person_outline_rounded,
                    title: 'My Role',
                    items: project.myRole,
                  ),
                if (project.challenges.isNotEmpty)
                  _ExperienceCard(
                    icon: Icons.extension_outlined,
                    title: 'Key Challenges',
                    items: project.challenges,
                  ),
                if (project.lessonsLearned.isNotEmpty)
                  _ExperienceCard(
                    icon: Icons.lightbulb_outline_rounded,
                    title: 'Lessons Learned',
                    items: project.lessonsLearned,
                  ),
              ];

              if (cards.isEmpty) {
                return const SizedBox.shrink();
              }

              final cardWidth = _calculateCardWidth(
                constraints.maxWidth,
                cards.length,
              );

              return Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                children: cards
                    .map((card) => SizedBox(width: cardWidth, child: card))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  double _calculateCardWidth(double maxWidth, int itemCount) {
    if (maxWidth < 720 || itemCount == 1) {
      return maxWidth;
    }

    if (maxWidth < 1100 || itemCount == 2) {
      return (maxWidth - AppSpacing.lg) / 2;
    }

    return (maxWidth - (AppSpacing.lg * 2)) / 3;
  }
}

class _ProjectMeta extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProjectMeta({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExperienceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> items;

  const _ExperienceCard({
    required this.icon,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: .10),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: .20),
              ),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.lg),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(top: 7),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      item,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
