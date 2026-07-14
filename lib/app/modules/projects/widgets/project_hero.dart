import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/project_asset_service.dart';
import '../../../core/services/url_launcher_service.dart';
import '../../../data/models/project_model.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/layouts/page_section.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';

class ProjectHero extends StatelessWidget {
  final ProjectModel project;

  const ProjectHero({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProjectBreadcrumb(project: project),
          const SizedBox(height: AppSpacing.xxl),
          LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 950;

              final content = _ProjectHeroContent(project: project);

              final preview = _ProjectPreview(project: project);

              if (!isDesktop) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    content,
                    const SizedBox(height: AppSpacing.xxl),
                    preview,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 6, child: content),
                  const SizedBox(width: AppSpacing.xxl),
                  Expanded(flex: 4, child: preview),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProjectBreadcrumb extends StatelessWidget {
  final ProjectModel project;

  const _ProjectBreadcrumb({required this.project});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TextButton.icon(
          onPressed: () => Get.offNamed(AppRoutes.projects),
          icon: const Icon(Icons.arrow_back_rounded, size: 18),
          label: const Text('Projects'),
        ),
        const Icon(
          Icons.chevron_right_rounded,
          size: 18,
          color: AppColors.textHint,
        ),
        Text(
          project.title,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ProjectHeroContent extends StatelessWidget {
  final ProjectModel project;

  const _ProjectHeroContent({required this.project});

  bool get hasDemoUrl {
    return project.demoUrl?.trim().isNotEmpty == true;
  }

  bool get hasGithubUrl {
    return project.githubUrl?.trim().isNotEmpty == true;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (project.category.trim().isNotEmpty)
              _ProjectBadge(label: project.category),
            if (project.status.trim().isNotEmpty)
              _ProjectBadge(label: project.status),
            if (project.year > 0) _ProjectBadge(label: project.year.toString()),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(project.title, style: Theme.of(context).textTheme.displayLarge),
        if (project.subtitle.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            project.subtitle,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: AppColors.primary),
          ),
        ],
        if (project.shortDescription.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(
              project.shortDescription,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
        if (project.technologies.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: project.technologies
                .take(6)
                .map((technology) => AppChip(label: technology))
                .toList(),
          ),
        ],
        if (hasDemoUrl || hasGithubUrl) ...[
          const SizedBox(height: AppSpacing.xxl),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              if (hasDemoUrl)
                AppButton(
                  label: 'Live Demo',
                  icon: Icons.open_in_new_rounded,
                  onPressed: () => _openDemo(context),
                ),
              if (hasGithubUrl)
                AppButton(
                  label: 'Source Code',
                  icon: Icons.code_rounded,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => _openSource(context),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _openDemo(BuildContext context) async {
    final url = project.demoUrl;

    if (url == null || url.trim().isEmpty) {
      return;
    }

    final opened = await UrlLauncherService.openDemo(url);

    if (!opened && context.mounted) {
      _showError(context, 'Live demo could not be opened.');
    }
  }

  Future<void> _openSource(BuildContext context) async {
    final url = project.githubUrl;

    if (url == null || url.trim().isEmpty) {
      return;
    }

    final opened = await UrlLauncherService.openGitHub(url);

    if (!opened && context.mounted) {
      _showError(context, 'Source code could not be opened.');
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }
}

class _ProjectBadge extends StatelessWidget {
  final String label;

  const _ProjectBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.primary.withValues(alpha: .25)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _ProjectPreview extends StatelessWidget {
  final ProjectModel project;

  const _ProjectPreview({required this.project});

  @override
  Widget build(BuildContext context) {
    final imagePath = ProjectAssetService.hero(project);

    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: .08),
              blurRadius: 32,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: _ProjectHeroImage(imagePath: imagePath),
        ),
      ),
    );
  }
}

class _ProjectHeroImage extends StatelessWidget {
  final String imagePath;

  const _ProjectHeroImage({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    if (imagePath.isEmpty) {
      return const _ProjectHeroPlaceholder();
    }

    if (_isNetworkImage(imagePath)) {
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) {
          return const _ProjectHeroError();
        },
      );
    }

    return Image.asset(
      imagePath,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) {
        return const _ProjectHeroError();
      },
    );
  }

  bool _isNetworkImage(String value) {
    final uri = Uri.tryParse(value);

    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }
}

class _ProjectHeroPlaceholder extends StatelessWidget {
  const _ProjectHeroPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.dashboard_customize_rounded,
        size: 88,
        color: AppColors.primary,
      ),
    );
  }
}

class _ProjectHeroError extends StatelessWidget {
  const _ProjectHeroError();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.broken_image_outlined,
        size: 72,
        color: AppColors.textHint,
      ),
    );
  }
}
