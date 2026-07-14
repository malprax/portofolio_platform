import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_chip.dart';
import '../../../../theme/app_spacing.dart';

class ProjectTechnologyWrap extends StatelessWidget {
  final List<String> technologies;
  final int limit;

  const ProjectTechnologyWrap({
    super.key,
    required this.technologies,
    this.limit = 4,
  });

  @override
  Widget build(BuildContext context) {
    final visibleTechnologies = technologies
        .where((technology) => technology.trim().isNotEmpty)
        .take(limit)
        .toList();

    if (visibleTechnologies.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: visibleTechnologies
          .map((technology) => AppChip(label: technology))
          .toList(),
    );
  }
}
