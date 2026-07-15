import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/models/project_model.dart';
import '../../../../core/services/project_asset_service.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../routes/app_routes.dart';
import '../../../../shared/layouts/page_section.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/section_title.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../controllers/home_controller.dart';

class FeaturedProjectsSection extends GetView<HomeController> {
  const FeaturedProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return PageSection(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'Featured Projects',
            subtitle:
                'Selected software platforms, SaaS products, robotics research, and engineering solutions built for real-world needs.',
          ),
          const SizedBox(height: AppSpacing.xl),
          Obx(() {
            if (controller.isLoading.value) {
              return const _FeaturedProjectsLoading();
            }

            if (controller.errorMessage.value.isNotEmpty) {
              return _FeaturedProjectsError(
                message: controller.errorMessage.value,
                onRetry: controller.loadProjects,
              );
            }

            final projects = controller.featuredProjects;

            if (projects.isEmpty) {
              return const _FeaturedProjectsEmpty();
            }

            return _FeaturedProjectsGrid(projects: projects);
          }),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: AppButton(
              label: 'Explore All Projects',
              icon: Icons.grid_view_rounded,
              variant: AppButtonVariant.secondary,
              onPressed: () => Get.toNamed(AppRoutes.projects),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedProjectsGrid extends StatelessWidget {
  final List<ProjectModel> projects;

  const _FeaturedProjectsGrid({required this.projects});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = _calculateCardWidth(
          constraints.maxWidth,
          projects.length,
        );

        return Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.lg,
          children: projects.map((project) {
            return SizedBox(
              width: cardWidth,
              child: _FeaturedProjectCard(project: project),
            );
          }).toList(),
        );
      },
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

class _FeaturedProjectCard extends StatefulWidget {
  final ProjectModel project;

  const _FeaturedProjectCard({required this.project});

  @override
  State<_FeaturedProjectCard> createState() => _FeaturedProjectCardState();
}

class _FeaturedProjectCardState extends State<_FeaturedProjectCard> {
  bool _hovered = false;

  void _openProject() {
    final route = AppRoutes.projectDetailFor(widget.project.slug);

    if (Get.isRegistered<AnalyticsService>()) {
      Get.find<AnalyticsService>().track('featured_project_opened', {
        'slug': widget.project.slug,
      });
    }
    Get.toNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() {
          _hovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _hovered = false;
        });
      },
      child: AnimatedScale(
        scale: _hovered ? 1.012 : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: AppCard(
          onTap: _openProject,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProjectPreview(project: project, hovered: _hovered),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (project.category.trim().isNotEmpty)
                    Text(
                      project.category.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        fontSize: 11,
                      ),
                    ),
                  if (project.status.trim().isNotEmpty)
                    _StatusBadge(label: project.status),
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
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
              if (project.technologies.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: project.technologies
                      .take(4)
                      .map((technology) => _TechnologyBadge(label: technology))
                      .toList(),
                ),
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
                        'View Case Study',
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

class _ProjectPreview extends StatelessWidget {
  final ProjectModel project;
  final bool hovered;

  const _ProjectPreview({required this.project, required this.hovered});

  @override
  Widget build(BuildContext context) {
    final imagePath = ProjectAssetService.thumbnail(project);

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
        child: imagePath.isEmpty
            ? const Center(
                child: Icon(
                  Icons.dashboard_customize_rounded,
                  size: 58,
                  color: AppColors.primary,
                ),
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) {
                    return const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        size: 48,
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

class _TechnologyBadge extends StatelessWidget {
  final String label;

  const _TechnologyBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;

  const _StatusBadge({required this.label});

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
        label,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FeaturedProjectsLoading extends StatelessWidget {
  const _FeaturedProjectsLoading();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 220,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _FeaturedProjectsError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _FeaturedProjectsError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 42,
            color: AppColors.error,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Try Again',
            icon: Icons.refresh_rounded,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

class _FeaturedProjectsEmpty extends StatelessWidget {
  const _FeaturedProjectsEmpty();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          const Icon(
            Icons.folder_open_rounded,
            size: 42,
            color: AppColors.textHint,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No featured projects available yet.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
