import 'package:flutter/material.dart';

import '../../../data/models/project_model.dart';
import '../../../shared/layouts/page_section.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';

class ProjectStatisticsSection extends StatelessWidget {
  final ProjectModel project;

  const ProjectStatisticsSection({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final statistics = project.statistics;

    final items = <_StatisticData>[
      _StatisticData(
        label: 'Duration',
        value: statistics.duration,
        icon: Icons.schedule_rounded,
      ),
      _StatisticData(
        label: 'Version',
        value: statistics.version,
        icon: Icons.verified_outlined,
      ),
      _StatisticData(
        label: 'Modules',
        value: statistics.modules.toString(),
        icon: Icons.widgets_outlined,
      ),
      _StatisticData(
        label: 'Screens',
        value: statistics.screens.toString(),
        icon: Icons.web_asset_outlined,
      ),
      _StatisticData(
        label: 'Lines of Code',
        value: _formatNumber(statistics.linesOfCode),
        icon: Icons.code_rounded,
      ),
      _StatisticData(
        label: 'Contributors',
        value: statistics.contributors.toString(),
        icon: Icons.groups_outlined,
      ),
    ];

    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Project Statistics',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(
              'A concise overview of the project scale and development scope.',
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
                children: items
                    .map(
                      (item) => SizedBox(
                        width: itemWidth,
                        child: _StatisticCard(item: item),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  double _calculateItemWidth(double maxWidth) {
    if (maxWidth < 600) {
      return maxWidth;
    }

    if (maxWidth < 1000) {
      return (maxWidth - AppSpacing.lg) / 2;
    }

    return (maxWidth - (AppSpacing.lg * 2)) / 3;
  }

  String _formatNumber(int value) {
    if (value <= 0) {
      return '-';
    }

    final number = value.toString();
    final buffer = StringBuffer();

    for (var index = 0; index < number.length; index++) {
      final remaining = number.length - index;

      buffer.write(number[index]);

      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write(',');
      }
    }

    return buffer.toString();
  }
}

class _StatisticCard extends StatelessWidget {
  final _StatisticData item;

  const _StatisticCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: .10),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: .22),
              ),
            ),
            child: Icon(item.icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.value.isEmpty ? '-' : item.value,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  item.label,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatisticData {
  final String label;
  final String value;
  final IconData icon;

  const _StatisticData({
    required this.label,
    required this.value,
    required this.icon,
  });
}
