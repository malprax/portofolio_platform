import 'package:flutter/material.dart';

import '../../../../shared/layouts/page_section.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/section_title.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';

class HomeProcessSection extends StatelessWidget {
  const HomeProcessSection({super.key});

  static const steps = [
    _ProcessStepData(
      number: '01',
      title: 'Understand the Problem',
      description:
          'Identify user needs, operational constraints, and the real problem that must be solved.',
      icon: Icons.search_rounded,
    ),
    _ProcessStepData(
      number: '02',
      title: 'Design the Architecture',
      description:
          'Define modules, data flow, reusable components, and a scalable technical foundation.',
      icon: Icons.account_tree_outlined,
    ),
    _ProcessStepData(
      number: '03',
      title: 'Develop the MVP',
      description:
          'Build the smallest usable product that validates the main workflow and business value.',
      icon: Icons.code_rounded,
    ),
    _ProcessStepData(
      number: '04',
      title: 'Test and Validate',
      description:
          'Verify functionality, responsiveness, data integrity, and critical user scenarios.',
      icon: Icons.fact_check_outlined,
    ),
    _ProcessStepData(
      number: '05',
      title: 'Deploy and Improve',
      description:
          'Release the product, monitor its use, and improve it based on evidence and feedback.',
      icon: Icons.rocket_launch_outlined,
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
            title: 'How I Build',
            subtitle:
                'A practical development process that connects real problems, scalable architecture, validation, and measurable impact.',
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
                children: steps
                    .map(
                      (step) => SizedBox(
                        width: itemWidth,
                        child: _ProcessStep(data: step),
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

class _ProcessStep extends StatelessWidget {
  final _ProcessStepData data;

  const _ProcessStep({required this.data});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: .12),
                  shape: BoxShape.circle,
                ),
                child: Icon(data.icon, color: AppColors.primary),
              ),
              const Spacer(),
              Text(
                data.number,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(data.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Text(data.description, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _ProcessStepData {
  final String number;
  final String title;
  final String description;
  final IconData icon;

  const _ProcessStepData({
    required this.number,
    required this.title,
    required this.description,
    required this.icon,
  });
}
