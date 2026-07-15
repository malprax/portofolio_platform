import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../shared/layouts/page_section.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/section_title.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../controllers/home_controller.dart';

class TeachingSection extends GetView<HomeController> {
  const TeachingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final teachingAreas = controller.teachingAreas.toList();
      return PageSection(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(
              title: 'Teaching & Academic Engagement',
              subtitle:
                  'Selected teaching areas spanning engineering fundamentals and software practice.',
            ),
            const SizedBox(height: AppSpacing.xl),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 900
                    ? 3
                    : constraints.maxWidth >= 600
                    ? 2
                    : 1;
                final width =
                    (constraints.maxWidth - AppSpacing.lg * (columns - 1)) /
                    columns;
                return Wrap(
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.lg,
                  children: teachingAreas
                      .map(
                        (area) => SizedBox(
                          width: width,
                          child: AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.menu_book_outlined,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  area.title,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(area.description),
                              ],
                            ),
                          ),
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
