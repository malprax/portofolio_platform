import 'package:flutter/material.dart';

import '../../../../shared/layouts/page_section.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/section_title.dart';
import '../../../../theme/app_spacing.dart';

class WhyChooseMeSection extends StatelessWidget {
  const WhyChooseMeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: 'Why Work With Me',
            subtitle:
                'A practical development approach that combines software engineering, research thinking, and long-term maintainability.',
          ),
          SizedBox(height: AppSpacing.xxl),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.lg,
            children: [
              _ReasonCard(
                icon: Icons.flash_on,
                title: 'Fast MVP Delivery',
                description:
                    'Build usable product versions quickly without sacrificing structure.',
              ),
              _ReasonCard(
                icon: Icons.account_tree,
                title: 'Clean Architecture',
                description:
                    'Modular GetX structure with repository pattern and reusable components.',
              ),
              _ReasonCard(
                icon: Icons.science,
                title: 'Research Driven',
                description:
                    'Engineering decisions supported by analysis, testing, and documentation.',
              ),
              _ReasonCard(
                icon: Icons.handshake,
                title: 'Long-Term Support',
                description:
                    'Designed for future maintenance, handover, and continuous improvement.',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReasonCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _ReasonCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 296,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 32),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            Text(description, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
