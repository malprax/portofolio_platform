import 'package:flutter/material.dart';

import '../../../core/services/project_asset_service.dart';
import '../../../data/models/project_model.dart';
import '../../../shared/layouts/page_section.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';

class ProjectGallery extends StatelessWidget {
  final ProjectModel project;

  const ProjectGallery({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final gallery = ProjectAssetService.gallery(project);

    if (gallery.isEmpty) {
      return const SizedBox.shrink();
    }

    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Project Gallery',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(
              'Screenshots and visual previews from the project development.',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = _calculateItemWidth(constraints.maxWidth);

              return Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                children: gallery.map((imagePath) {
                  return SizedBox(
                    width: itemWidth,
                    child: _GalleryItem(
                      imagePath: imagePath,
                      onTap: () => _openPreview(context, imagePath),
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

  double _calculateItemWidth(double maxWidth) {
    if (maxWidth < 700) {
      return maxWidth;
    }

    if (maxWidth < 1100) {
      return (maxWidth - AppSpacing.lg) / 2;
    }

    return (maxWidth - (AppSpacing.lg * 2)) / 3;
  }

  void _openPreview(BuildContext context, String imagePath) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .88),
      builder: (_) {
        return _GalleryPreview(imagePath: imagePath);
      },
    );
  }
}

class _GalleryItem extends StatefulWidget {
  final String imagePath;
  final VoidCallback onTap;

  const _GalleryItem({required this.imagePath, required this.onTap});

  @override
  State<_GalleryItem> createState() => _GalleryItemState();
}

class _GalleryItemState extends State<_GalleryItem> {
  bool _hovered = false;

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
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _hovered ? 1.015 : 1,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: _hovered
                      ? AppColors.primary.withValues(alpha: .60)
                      : AppColors.border,
                ),
                boxShadow: _hovered
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: .12),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ]
                    : const [],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _ProjectGalleryImage(
                      imagePath: widget.imagePath,
                      fit: BoxFit.cover,
                    ),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: _hovered ? 1 : 0,
                      child: Container(
                        color: Colors.black.withValues(alpha: .35),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.zoom_in_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectGalleryImage extends StatelessWidget {
  final String imagePath;
  final BoxFit fit;

  const _ProjectGalleryImage({required this.imagePath, required this.fit});

  @override
  Widget build(BuildContext context) {
    if (_isNetworkImage(imagePath)) {
      return Image.network(
        imagePath,
        fit: fit,
        errorBuilder: (_, _, _) {
          return const _GalleryFallback();
        },
      );
    }

    return Image.asset(
      imagePath,
      fit: fit,
      errorBuilder: (_, _, _) {
        return const _GalleryFallback();
      },
    );
  }

  bool _isNetworkImage(String value) {
    final uri = Uri.tryParse(value);

    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }
}

class _GalleryFallback extends StatelessWidget {
  const _GalleryFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      alignment: Alignment.center,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.broken_image_outlined,
            color: AppColors.textHint,
            size: 48,
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            'Image unavailable',
            style: TextStyle(color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}

class _GalleryPreview extends StatelessWidget {
  final String imagePath;

  const _GalleryPreview({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          InteractiveViewer(
            minScale: .8,
            maxScale: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: _ProjectGalleryImage(
                imagePath: imagePath,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: IconButton.filled(
              tooltip: 'Close',
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
        ],
      ),
    );
  }
}
