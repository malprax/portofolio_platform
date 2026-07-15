import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:portofolio_platform/app/shared/widgets/skill_chip.dart';

import '../../../shared/layouts/page_section.dart';
import '../../../shared/layouts/portfolio_page.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_title.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../data/models/professional_area_model.dart';
import '../../../data/models/professional_profile_model.dart';
import '../controllers/about_controller.dart';

class AboutView extends GetView<AboutController> {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    return PortfolioPage(
      child: Obx(() {
        final areas = controller.researchAreas.toList();
        return Column(
          children: [
            _AboutHeroSection(profile: controller.profile.value),
            _SkillsSection(areas: areas),
            const _FocusSection(),
            const _PhilosophySection(),
          ],
        );
      }),
    );
  }
}

class _AboutHeroSection extends StatelessWidget {
  final ProfessionalProfileModel? profile;
  const _AboutHeroSection({required this.profile});

  @override
  Widget build(BuildContext context) {
    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: 'About Me',
            subtitle: profile == null
                ? 'Lecturer, Software Engineer, and Applied Researcher.'
                : '${profile!.academicTitle} • ${profile!.professionalTitle}',
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            "Hi, I'm ${profile?.fullName.isNotEmpty == true ? profile!.fullName : 'Aulia Sabril'}.",
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Text(
              profile?.biography.isNotEmpty == true
                  ? profile!.biography
                  : 'Building impactful software, conducting applied research, and bridging academia with industry.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillsSection extends StatelessWidget {
  final List<ProfessionalAreaModel> areas;
  const _SkillsSection({required this.areas});

  @override
  Widget build(BuildContext context) {
    return PageSection(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(title: 'What I Do'),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: areas
                .map((area) => SkillChip(label: area.title))
                .toList(),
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
