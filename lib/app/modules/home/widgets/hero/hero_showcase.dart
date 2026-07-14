import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../routes/app_routes.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';

class HeroShowcase extends StatefulWidget {
  final double maxWidth;

  const HeroShowcase({super.key, this.maxWidth = 420});

  @override
  State<HeroShowcase> createState() => _HeroShowcaseState();
}

class _HeroShowcaseState extends State<HeroShowcase> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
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
        scale: _hovered ? 1.015 : 1,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.maxWidth),
          child: SizedBox(
            width: double.infinity,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: .92),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: _hovered
                      ? AppColors.primary.withValues(alpha: .55)
                      : AppColors.border,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(
                      alpha: _hovered ? .13 : .07,
                    ),
                    blurRadius: _hovered ? 30 : 22,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ShowcaseHeader(),
                  SizedBox(height: AppSpacing.lg),
                  _ProjectPreview(
                    slug: 'kavela',
                    icon: Icons.map_outlined,
                    title: 'Kavela',
                    subtitle: 'Interactive Spatial Platform',
                    status: 'In Development',
                  ),
                  SizedBox(height: AppSpacing.md),
                  _ProjectPreview(
                    slug: 'haramain-platform',
                    icon: Icons.flight_takeoff_rounded,
                    title: 'Haramain',
                    subtitle: 'Travel & Umrah SaaS',
                    status: 'MVP',
                  ),
                  SizedBox(height: AppSpacing.md),
                  _ProjectPreview(
                    slug: 'swarm-drone-research',
                    icon: Icons.precision_manufacturing_outlined,
                    title: 'Swarm Drone',
                    subtitle: 'Robotics Research',
                    status: 'Research',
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

class _ShowcaseHeader extends StatelessWidget {
  const _ShowcaseHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            color: AppColors.success,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            'CURRENT WORK',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        const Icon(
          Icons.auto_awesome_outlined,
          size: 18,
          color: AppColors.primary,
        ),
      ],
    );
  }
}

class _ProjectPreview extends StatefulWidget {
  final String slug;
  final IconData icon;
  final String title;
  final String subtitle;
  final String status;

  const _ProjectPreview({
    required this.slug,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
  });

  @override
  State<_ProjectPreview> createState() => _ProjectPreviewState();
}

class _ProjectPreviewState extends State<_ProjectPreview> {
  bool _hovered = false;

  void _openProject() {
    final route = AppRoutes.projectDetail.replaceFirst(':slug', widget.slug);

    Get.toNamed(route);
  }

  @override
  Widget build(BuildContext context) {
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
      child: InkWell(
        onTap: _openProject,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: _hovered
                ? AppColors.primary.withValues(alpha: .08)
                : AppColors.surfaceSoft.withValues(alpha: .72),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: _hovered
                  ? AppColors.primary.withValues(alpha: .45)
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: _hovered ? .18 : .10,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(widget.icon, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      widget.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                flex: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      constraints: const BoxConstraints(maxWidth: 110),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                      ),
                      child: Text(
                        widget.status,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AnimatedSlide(
                      offset: _hovered ? Offset.zero : const Offset(-.25, 0),
                      duration: const Duration(milliseconds: 180),
                      child: AnimatedOpacity(
                        opacity: _hovered ? 1 : .45,
                        duration: const Duration(milliseconds: 180),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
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
