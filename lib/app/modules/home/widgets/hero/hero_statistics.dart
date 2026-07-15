import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../shared/widgets/app_stat.dart';
import '../../../../theme/app_spacing.dart';

import '../../controllers/home_controller.dart';

class HeroStatistics extends GetView<HomeController> {
  const HeroStatistics({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;

        return Obx(() {
          final stats = [
            (controller.projectCount.toString(), 'Projects'),
            (controller.technologyCount.toString(), 'Technologies'),
            (controller.researchProjectCount.toString(), 'Research Projects'),
            ('${controller.yearsOfExperience}+', 'Years of Experience'),
            if (controller.publications.isNotEmpty)
              (controller.publications.length.toString(), 'Publications'),
            if (controller.intellectualProperty.isNotEmpty)
              (
                controller.intellectualProperty.length.toString(),
                'Intellectual Property',
              ),
          ];

          if (isMobile) {
            return Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.lg,
              children: stats
                  .map(
                    (stat) => SizedBox(
                      width: (constraints.maxWidth - AppSpacing.xl) / 2,
                      child: AppStat(value: stat.$1, label: stat.$2),
                    ),
                  )
                  .toList(),
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < stats.length; index++) ...[
                if (index > 0) const SizedBox(width: AppSpacing.xl),
                Expanded(
                  child: AppStat(
                    value: stats[index].$1,
                    label: stats[index].$2,
                  ),
                ),
              ],
            ],
          );
        });
      },
    );
  }
}
