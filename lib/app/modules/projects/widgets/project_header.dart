import 'package:flutter/material.dart';

import '../../../shared/layouts/page_section.dart';
import '../../../shared/widgets/section_title.dart';
import '../../../theme/app_spacing.dart';

class ProjectHeader extends StatelessWidget {
  const ProjectHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'Selected Projects',
            subtitle:
                'A collection of production software, SaaS platforms, artificial intelligence applications, IoT systems, and robotics research.',
          ),
          const SizedBox(height: AppSpacing.xxl),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Text(
              'Each project demonstrates a practical engineering approach, modular architecture, reusable components, and solutions developed for real-world problems.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}
