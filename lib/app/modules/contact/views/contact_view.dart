import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/layouts/page_section.dart';
import '../../../shared/layouts/portfolio_page.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_title.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';

class ContactView extends StatelessWidget {
  const ContactView({super.key});

  @override
  Widget build(BuildContext context) {
    return const PortfolioPage(
      child: Column(
        children: [
          _HeroSection(),
          _ContactSection(),
          _AvailabilitySection(),
          _CallToActionSection(),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'Let’s Build Something Great',
            subtitle:
                'Available for software development, Flutter consulting, SaaS architecture, AI, robotics, and research collaboration.',
          ),
          const SizedBox(height: AppSpacing.xxl),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Text(
              'Whether you need a production-ready Flutter application, enterprise platform, research collaboration, or MVP development, I would be happy to discuss your project.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactSection extends StatelessWidget {
  const _ContactSection();

  @override
  Widget build(BuildContext context) {
    return const PageSection(
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.lg,
        children: [
          _ContactCard(
            title: 'Email',
            value: 'kingmalprax@gmail.com',
            button: 'Send Email',
          ),
          _ContactCard(
            title: 'GitHub',
            value: 'github.com/malprax',
            button: 'Visit GitHub',
          ),
          _ContactCard(
            title: 'LinkedIn',
            value: 'linkedin.com/in/aulia-sabril-7887a2337',
            button: 'Open LinkedIn',
          ),
          _ContactCard(
            title: 'Google Scholar',
            value: 'Research publications & citations',
            button: 'View Publications',
          ),
        ],
      ),
    );
  }
}

class _AvailabilitySection extends StatelessWidget {
  const _AvailabilitySection();

  @override
  Widget build(BuildContext context) {
    return PageSection(
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Available For',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              '• Flutter Mobile Applications\n'
              '• Flutter Web Platforms\n'
              '• SaaS Architecture\n'
              '• Enterprise Dashboard\n'
              '• Multi-Tenant Systems\n'
              '• IoT Platforms\n'
              '• Robotics Research\n'
              '• AI Integration\n'
              '• MVP Development\n'
              '• Technical Consulting',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _CallToActionSection extends StatelessWidget {
  const _CallToActionSection();

  @override
  Widget build(BuildContext context) {
    return PageSection(
      padding: const EdgeInsets.only(
        top: AppSpacing.xxl,
        bottom: AppSpacing.section,
      ),
      child: Center(
        child: Column(
          children: [
            Text(
              'Ready to start your next project?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Let’s discuss your idea and build something amazing together.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              alignment: WrapAlignment.center,
              children: [
                AppButton(label: 'Email Me', onPressed: () {}),
                AppButton(
                  label: 'Schedule Meeting',
                  variant: AppButtonVariant.secondary,
                  onPressed: () => Get.toNamed(AppRoutes.contact),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final String title;
  final String value;
  final String button;

  const _ContactCard({
    required this.title,
    required this.value,
    required this.button,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 405,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            Text(value, style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: button,
              variant: AppButtonVariant.secondary,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
