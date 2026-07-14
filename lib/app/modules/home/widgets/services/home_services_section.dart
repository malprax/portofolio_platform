import 'package:flutter/material.dart';

import '../../../../shared/layouts/page_section.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/section_title.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';

class HomeServicesSection extends StatelessWidget {
  const HomeServicesSection({super.key});

  static const services = [
    _ServiceData(
      title: 'Flutter Applications',
      description:
          'Cross-platform mobile, web, and desktop applications with modular and maintainable architecture.',
      icon: Icons.phone_android_rounded,
    ),
    _ServiceData(
      title: 'SaaS Platforms',
      description:
          'Scalable software platforms, admin dashboards, multi-role systems, and operational workflows.',
      icon: Icons.cloud_outlined,
    ),
    _ServiceData(
      title: 'AI Integration',
      description:
          'AI assistants, tool calling, computer vision, object detection, and intelligent application features.',
      icon: Icons.auto_awesome_outlined,
    ),
    _ServiceData(
      title: 'IoT Systems',
      description:
          'Monitoring platforms, sensor integration, embedded devices, dashboards, and reporting systems.',
      icon: Icons.sensors_rounded,
    ),
    _ServiceData(
      title: 'Robotics Research',
      description:
          'Autonomous systems, swarm robotics, simulation, computer vision, and multi-agent coordination.',
      icon: Icons.precision_manufacturing_outlined,
    ),
    _ServiceData(
      title: 'Technical Collaboration',
      description:
          'MVP development, software architecture, research collaboration, documentation, and technical consulting.',
      icon: Icons.handshake_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return PageSection(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'What I Can Build',
            subtitle:
                'Software and engineering solutions for startups, organizations, educational institutions, and research teams.',
          ),
          const SizedBox(height: AppSpacing.xxl),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth < 700
                  ? constraints.maxWidth
                  : constraints.maxWidth < 1100
                  ? (constraints.maxWidth - AppSpacing.lg) / 2
                  : (constraints.maxWidth - (AppSpacing.lg * 2)) / 3;

              return Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                children: services
                    .map(
                      (service) => SizedBox(
                        width: itemWidth,
                        child: _ServiceCard(data: service),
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
}

class _ServiceCard extends StatelessWidget {
  final _ServiceData data;

  const _ServiceCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(data.icon, size: 34, color: AppColors.primary),
          const SizedBox(height: AppSpacing.lg),
          Text(data.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Text(data.description, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _ServiceData {
  final String title;
  final String description;
  final IconData icon;

  const _ServiceData({
    required this.title,
    required this.description,
    required this.icon,
  });
}
