import 'package:flutter/material.dart';

import '../../../../shared/layouts/page_section.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/section_title.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';

class ResearchSection extends StatelessWidget {
  const ResearchSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: 'Research & Engineering Focus',
            subtitle:
                'Research experience helps me build systems with clearer validation, stronger architecture, and better technical reasoning.',
          ),
          SizedBox(height: AppSpacing.xxl),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.lg,
            children: [
              _ResearchCard(
                title: 'Swarm Drone Systems',
                description:
                    'Multi-agent drone simulation, leader election, indoor search mission, and time-history analysis.',
              ),
              _ResearchCard(
                title: 'VeriPalm Carbon',
                description:
                    'IoT-based carbon monitoring concept for palm plantation with sensor data validation and reporting.',
              ),
              _ResearchCard(
                title: 'AI & Computer Vision',
                description:
                    'Object detection, camera-based interaction, and intelligent assistant integration for practical applications.',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResearchCard extends StatelessWidget {
  final String title;
  final String description;

  const _ResearchCard({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 405,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Research', style: TextStyle(color: AppColors.primary)),
            const SizedBox(height: AppSpacing.sm),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            Text(description, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
