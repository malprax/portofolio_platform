import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_stat.dart';
import '../../../../theme/app_spacing.dart';

class HeroStatistics extends StatelessWidget {
  const HeroStatistics({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;

        if (isMobile) {
          return const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppStat(value: '20+', label: 'Software Projects'),
              SizedBox(height: AppSpacing.lg),
              AppStat(value: '10+', label: 'Years Experience'),
              SizedBox(height: AppSpacing.lg),
              AppStat(value: '15+', label: 'Research Projects'),
            ],
          );
        }

        return const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppStat(value: '20+', label: 'Software Projects'),
            ),
            SizedBox(width: AppSpacing.xl),
            Expanded(
              child: AppStat(value: '10+', label: 'Years Experience'),
            ),
            SizedBox(width: AppSpacing.xl),
            Expanded(
              child: AppStat(value: '15+', label: 'Research Projects'),
            ),
          ],
        );
      },
    );
  }
}
