import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/models/professional_area_model.dart';
import '../../../../shared/layouts/page_section.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/section_title.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../controllers/home_controller.dart';

class ResearchSection extends GetView<HomeController> {
  const ResearchSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final areas = controller.professionalAreas.toList();
      return PageSection(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(
              title: 'Research & Professional Areas',
              subtitle:
                  'Areas connecting applied research, software engineering, and engineering education.',
            ),
            const SizedBox(height: AppSpacing.xl),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1050
                    ? 4
                    : constraints.maxWidth >= 650
                    ? 2
                    : 1;
                final width =
                    (constraints.maxWidth - AppSpacing.lg * (columns - 1)) /
                    columns;
                return Wrap(
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.lg,
                  children: areas
                      .map(
                        (area) => SizedBox(
                          width: width,
                          child: _AreaCard(area: area),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      );
    });
  }
}

class _AreaCard extends StatelessWidget {
  final ProfessionalAreaModel area;

  const _AreaCard({required this.area});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_iconFor(area.iconName), color: AppColors.primary),
          const SizedBox(height: AppSpacing.md),
          Text(area.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(area.description, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  IconData _iconFor(String name) => switch (name) {
    'psychology' => Icons.psychology_outlined,
    'visibility' => Icons.visibility_outlined,
    'robotics' => Icons.precision_manufacturing_outlined,
    'sensors' => Icons.sensors_outlined,
    'architecture' => Icons.account_tree_outlined,
    'devices' => Icons.devices_outlined,
    'science' => Icons.science_outlined,
    'school' => Icons.school_outlined,
    _ => Icons.topic_outlined,
  };
}
