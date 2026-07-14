import 'package:flutter/material.dart';

import '../../../../core/services/project_asset_service.dart';
import '../../../../data/models/project_model.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';

class ProjectThumbnail extends StatelessWidget {
  final ProjectModel project;
  final bool hovered;

  const ProjectThumbnail({
    super.key,
    required this.project,
    required this.hovered,
  });

  @override
  Widget build(BuildContext context) {
    final imagePath = ProjectAssetService.thumbnail(project);

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                color: AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: hovered
                      ? AppColors.primary.withValues(alpha: .55)
                      : AppColors.border,
                ),
              ),
              child: _ProjectImage(imagePath: imagePath),
            ),
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: hovered ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.background.withValues(alpha: .68),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View Project',
                          style: TextStyle(
                            color: AppColors.background,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Icon(
                          Icons.arrow_outward_rounded,
                          size: 18,
                          color: AppColors.background,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectImage extends StatelessWidget {
  final String imagePath;

  const _ProjectImage({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    if (imagePath.isEmpty) {
      return const _ProjectImagePlaceholder();
    }

    if (_isNetworkImage(imagePath)) {
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) {
          return const _ProjectImageError();
        },
      );
    }

    return Image.asset(
      imagePath,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) {
        return const _ProjectImageError();
      },
    );
  }

  bool _isNetworkImage(String value) {
    final uri = Uri.tryParse(value);

    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }
}

class _ProjectImagePlaceholder extends StatelessWidget {
  const _ProjectImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.dashboard_customize_rounded,
        size: 52,
        color: AppColors.primary,
      ),
    );
  }
}

class _ProjectImageError extends StatelessWidget {
  const _ProjectImageError();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.broken_image_outlined,
        size: 48,
        color: AppColors.textHint,
      ),
    );
  }
}
