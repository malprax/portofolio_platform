import 'package:flutter/material.dart';
import 'package:portofolio_platform/app/shared/widgets/skill_chip.dart';

import '../../../shared/layouts/page_section.dart';
import '../../../shared/layouts/portfolio_page.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_title.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    return const PortfolioPage(
      child: Column(
        children: [
          _AboutHeroSection(),
          _SkillsSection(),
          _FocusSection(),
          _PhilosophySection(),
          _AboutActionSection(),
        ],
      ),
    );
  }
}

class _AboutHeroSection extends StatelessWidget {
  const _AboutHeroSection();

  @override
  Widget build(BuildContext context) {
    return PageSection(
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
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Text(
              'I build scalable software platforms, interactive spatial systems, and intelligent robotic solutions. '
              'My work combines software engineering, robotics research, and academic experience to create practical solutions for real-world problems.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillsSection extends StatelessWidget {
  const _SkillsSection();

  @override
  Widget build(BuildContext context) {
    return const PageSection(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(title: 'What I Do'),
          SizedBox(height: AppSpacing.lg),
          Wrap(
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
        ],
      ),
    );
  }
}

class _FocusSection extends StatelessWidget {
  const _FocusSection();

  @override
  Widget build(BuildContext context) {
    return const PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: 'Current Focus',
            subtitle:
                'The main platforms and research areas I am actively developing.',
          ),
          SizedBox(height: AppSpacing.xxl),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.lg,
            children: [
              _FocusCard(
                title: 'Kavela',
                description:
                    'Interactive Spatial Platform for property plot finder, exhibition maps, tenant booking, seat management, and visual layout systems.',
              ),
              _FocusCard(
                title: 'Haramain Platform',
                description:
                    'White-label travel and Umrah management platform with package management, jamaah data, seat booking, itinerary, and operational dashboard.',
              ),
              _FocusCard(
                title: 'Swarm Drone Research',
                description:
                    'Research on autonomous multi-agent drone systems for indoor search missions, simulation, and coordination analysis.',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhilosophySection extends StatelessWidget {
  const _PhilosophySection();

  @override
  Widget build(BuildContext context) {
    return PageSection(
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Philosophy',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '"Build once, reuse everywhere."',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutActionSection extends StatelessWidget {
  const _AboutActionSection();

  @override
  Widget build(BuildContext context) {
    return PageSection(
      padding: const EdgeInsets.only(
        top: AppSpacing.xxl,
        bottom: AppSpacing.section,
      ),
      child: Wrap(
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
    );
  }
}

class _FocusCard extends StatelessWidget {
  final String title;
  final String description;

  const _FocusCard({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 405,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(description, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
