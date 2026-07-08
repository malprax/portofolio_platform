import 'package:flutter/material.dart';

import '../../../shared/components/skill_chip.dart';
import '../../../shared/layouts/portfolio_page.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_title.dart';
import '../../../theme/app_spacing.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    return PortfolioPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'About Me',
            subtitle:
                'Software Developer, Robotics Researcher, and Lecturer focused on building practical software platforms and intelligent robotic systems.',
          ),

          const SizedBox(height: AppSpacing.xxl),

          Text(
            "Hi, I'm Aulia Sabril.",
            style: Theme.of(context).textTheme.headlineMedium,
          ),

          const SizedBox(height: AppSpacing.md),

          Text(
            'I build scalable software platforms, interactive spatial systems, and intelligent robotic solutions. '
            'My work combines software engineering, robotics research, and academic experience to create practical solutions for real-world problems.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),

          const SizedBox(height: AppSpacing.section),

          const SectionTitle(title: 'What I Do'),

          const SizedBox(height: AppSpacing.lg),

          const Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              SkillChip(label: 'Flutter Development'),
              SkillChip(label: 'Cross Platform Apps'),
              SkillChip(label: 'GetX Architecture'),
              SkillChip(label: 'PocketBase Backend'),
              SkillChip(label: 'Multi-Tenant SaaS'),
              SkillChip(label: 'Interactive Spatial Platform'),
              SkillChip(label: 'Robotics Research'),
              SkillChip(label: 'Computer Vision'),
              SkillChip(label: 'IoT & Embedded Systems'),
              SkillChip(label: 'Research Publication'),
            ],
          ),

          const SizedBox(height: AppSpacing.section),

          const SectionTitle(
            title: 'Current Focus',
            subtitle:
                'The main platforms and research areas I am actively developing.',
          ),

          const SizedBox(height: AppSpacing.lg),

          const _FocusCard(
            title: 'Kavela',
            description:
                'Interactive Spatial Platform for property plot finder, exhibition maps, tenant booking, seat management, and visual layout systems.',
          ),

          const SizedBox(height: AppSpacing.md),

          const _FocusCard(
            title: 'Haramain Platform',
            description:
                'White-label travel and Umrah management platform with package management, jamaah data, seat booking, itinerary, and operational dashboard.',
          ),

          const SizedBox(height: AppSpacing.md),

          const _FocusCard(
            title: 'Swarm Drone Research',
            description:
                'Research on autonomous multi-agent drone systems for indoor search missions, simulation, and coordination analysis.',
          ),

          const SizedBox(height: AppSpacing.section),

          const SectionTitle(title: 'Philosophy'),

          const SizedBox(height: AppSpacing.lg),

          AppCard(
            child: Text(
              '"Build once, reuse everywhere."',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontStyle: FontStyle.italic),
            ),
          ),

          const SizedBox(height: AppSpacing.section),

          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              AppButton(label: 'Download CV', onPressed: () {}),
              AppButton(
                label: 'GitHub',
                variant: AppButtonVariant.secondary,
                onPressed: () {},
              ),
              AppButton(
                label: 'LinkedIn',
                variant: AppButtonVariant.secondary,
                onPressed: () {},
              ),
              AppButton(
                label: 'Email',
                variant: AppButtonVariant.secondary,
                onPressed: () {},
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.section),
        ],
      ),
    );
  }
}

class _FocusCard extends StatelessWidget {
  final String title;
  final String description;

  const _FocusCard({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Text(description, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
