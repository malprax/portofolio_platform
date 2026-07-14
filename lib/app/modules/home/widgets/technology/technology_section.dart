import 'package:flutter/material.dart';
import 'package:portofolio_platform/app/shared/widgets/skill_chip.dart';

import '../../../../shared/layouts/page_section.dart';
import '../../../../shared/widgets/section_title.dart';
import '../../../../theme/app_spacing.dart';

class TechnologySection extends StatelessWidget {
  const TechnologySection({super.key});

  static const technologies = [
    'Flutter',

    'GetX',

    'PocketBase',

    'Supabase',

    'Python',

    'OpenCV',

    'ROS2',

    'Arduino',

    'ESP32',

    'Raspberry Pi',

    'IoT',

    'REST API',
  ];

  @override
  Widget build(BuildContext context) {
    return PageSection(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'Trusted Technologies',
            subtitle:
                'Modern tools and platforms used to build scalable mobile, web, IoT, and research-based applications.',
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: technologies
                .map<Widget>((tech) => SkillChip(label: tech))
                .toList(),
          ),
        ],
      ),
    );
  }
}
