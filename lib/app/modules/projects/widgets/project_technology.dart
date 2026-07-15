import 'package:flutter/material.dart';

import '../../../data/models/project_model.dart';
import '../../../core/services/project_asset_service.dart';
import '../../../shared/layouts/page_section.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';

class ProjectTechnology extends StatelessWidget {
  final ProjectModel project;

  const ProjectTechnology({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final architecturePath = ProjectAssetService.architecture(project);

    return PageSection(
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Technology & Architecture',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Text(
                project.architectureDescription,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            if (project.technologies.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Technology Stack',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: project.technologies
                    .map((technology) => AppChip(label: technology))
                    .toList(),
              ),
            ],
            if (project.platforms.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Supported Platforms',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: project.platforms
                    .map(
                      (platform) => AppChip(
                        label: platform,
                        icon: _platformIcon(platform),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
            _ArchitecturePreview(imagePath: architecturePath),
          ],
        ),
      ),
    );
  }

  IconData _platformIcon(String platform) {
    switch (platform.toLowerCase()) {
      case 'android':
        return Icons.android_rounded;
      case 'ios':
        return Icons.phone_iphone_rounded;
      case 'web':
        return Icons.language_rounded;
      case 'linux':
        return Icons.computer_rounded;
      case 'raspberry pi':
      case 'iot device':
        return Icons.memory_rounded;
      case 'simulation':
        return Icons.view_in_ar_rounded;
      default:
        return Icons.devices_rounded;
    }
  }
}

class _ArchitecturePreview extends StatelessWidget {
  final String imagePath;

  const _ArchitecturePreview({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: imagePath.isEmpty
            ? const _ArchitecturePlaceholder()
            : Image.asset(
                imagePath,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) {
                  return const _ArchitecturePlaceholder();
                },
              ),
      ),
    );
  }
}

class _ArchitecturePlaceholder extends StatelessWidget {
  const _ArchitecturePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceSoft,
      alignment: Alignment.center,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.account_tree_outlined,
            size: 56,
            color: AppColors.textHint,
          ),
          SizedBox(height: AppSpacing.md),
          Text(
            'Architecture diagram coming soon',
            style: TextStyle(color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}
