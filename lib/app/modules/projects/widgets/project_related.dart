import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/project_model.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/layouts/page_section.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../controllers/project_detail_controller.dart';

class ProjectRelated extends StatelessWidget {
  final ProjectModel currentProject;
  final List<ProjectModel> projects;
  final int limit;

  const ProjectRelated({
    super.key,
    required this.currentProject,
    required this.projects,
    this.limit = 3,
  });

  List<ProjectModel> get relatedProjects {
    final candidates =
        projects
            .where((project) => project.slug != currentProject.slug)
            .map(
              (project) => _ScoredProject(
                project: project,
                score: _calculateScore(project),
              ),
            )
            .toList()
          ..sort(_compareProjects);

    return candidates.take(limit).map((item) => item.project).toList();
  }

  int _compareProjects(_ScoredProject first, _ScoredProject second) {
    final scoreComparison = second.score.compareTo(first.score);

    if (scoreComparison != 0) {
      return scoreComparison;
    }

    final yearComparison = second.project.year.compareTo(first.project.year);

    if (yearComparison != 0) {
      return yearComparison;
    }

    return first.project.title.compareTo(second.project.title);
  }

  int _calculateScore(ProjectModel candidate) {
    var score = 0;

    if (_normalize(candidate.category) == _normalize(currentProject.category)) {
      score += 5;
    }

    final currentTechnologies = currentProject.technologies
        .map(_normalize)
        .where((technology) => technology.isNotEmpty)
        .toSet();

    final candidateTechnologies = candidate.technologies
        .map(_normalize)
        .where((technology) => technology.isNotEmpty)
        .toSet();

    final matchingTechnologies = currentTechnologies.intersection(
      candidateTechnologies,
    );

    score += matchingTechnologies.length * 3;

    if (_normalize(candidate.status) == _normalize(currentProject.status)) {
      score += 1;
    }

    final yearDifference = (candidate.year - currentProject.year).abs();

    if (yearDifference <= 1) {
      score += 1;
    }

    return score;
  }

  String _normalize(String value) {
    return value.trim().toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final related = relatedProjects;

    if (related.isEmpty) {
      return const SizedBox.shrink();
    }

    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Related Projects',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(
              'Explore other software platforms and engineering projects '
              'with related technologies, categories, and development context.',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = _calculateCardWidth(
                constraints.maxWidth,
                related.length,
              );

              return Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                children: related.map((project) {
                  return SizedBox(
                    width: cardWidth,
                    child: _RelatedProjectCard(
                      project: project,
                      score: _calculateScore(project),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  double _calculateCardWidth(double maxWidth, int itemCount) {
    if (maxWidth < 700 || itemCount == 1) {
      return maxWidth;
    }

    if (maxWidth < 1100 || itemCount == 2) {
      return (maxWidth - AppSpacing.lg) / 2;
    }

    return (maxWidth - (AppSpacing.lg * 2)) / 3;
  }
}

class _RelatedProjectCard extends StatefulWidget {
  final ProjectModel project;
  final int score;

  const _RelatedProjectCard({required this.project, required this.score});

  @override
  State<_RelatedProjectCard> createState() => _RelatedProjectCardState();
}

class _RelatedProjectCardState extends State<_RelatedProjectCard> {
  bool _hovered = false;
  bool _isNavigating = false;

  Future<void> _openProject() async {
    if (_isNavigating) {
      return;
    }

    _isNavigating = true;

    final targetRoute = AppRoutes.projectDetail.replaceFirst(
      ':slug',
      widget.project.slug,
    );

    if (Get.isRegistered<ProjectDetailController>()) {
      await Get.delete<ProjectDetailController>(force: true);
    }

    await Get.offNamed(targetRoute, preventDuplicates: false);

    _isNavigating = false;
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        if (!mounted) {
          return;
        }

        setState(() {
          _hovered = true;
        });
      },
      onExit: (_) {
        if (!mounted) {
          return;
        }

        setState(() {
          _hovered = false;
        });
      },
      child: AnimatedScale(
        scale: _hovered ? 1.015 : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: AppCard(
          onTap: _openProject,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProjectThumbnail(project: project, hovered: _hovered),
              const SizedBox(height: AppSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      project.category.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .9,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _RelevanceBadge(score: widget.score),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                project.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (project.subtitle.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  project.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (project.shortDescription.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  project.shortDescription,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
              if (project.technologies.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                _TechnologyWrap(technologies: project.technologies),
              ],
              const SizedBox(height: AppSpacing.lg),
              InkWell(
                onTap: _openProject,
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View Project',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectThumbnail extends StatelessWidget {
  final ProjectModel project;
  final bool hovered;

  const _ProjectThumbnail({required this.project, required this.hovered});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: hovered
                ? AppColors.primary.withValues(alpha: .55)
                : AppColors.border,
          ),
          boxShadow: hovered
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: .10),
                    blurRadius: 22,
                    offset: const Offset(0, 12),
                  ),
                ]
              : const [],
        ),
        child: project.thumbnail.trim().isEmpty
            ? const Center(
                child: Icon(
                  Icons.dashboard_customize_rounded,
                  size: 48,
                  color: AppColors.primary,
                ),
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: Image.asset(
                  project.thumbnail,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) {
                    return const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        size: 44,
                        color: AppColors.textHint,
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}

class _TechnologyWrap extends StatelessWidget {
  final List<String> technologies;

  const _TechnologyWrap({required this.technologies});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: technologies
          .where((technology) => technology.trim().isNotEmpty)
          .take(4)
          .map(
            (technology) => Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                technology,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _RelevanceBadge extends StatelessWidget {
  final int score;

  const _RelevanceBadge({required this.score});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.primary.withValues(alpha: .20)),
      ),
      child: Text(
        '$score pts',
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ScoredProject {
  final ProjectModel project;
  final int score;

  const _ScoredProject({required this.project, required this.score});
}
