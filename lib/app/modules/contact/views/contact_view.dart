import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../core/constants/app_links.dart';
import '../../../core/services/url_launcher_service.dart';
import '../../../shared/layouts/page_section.dart';
import '../../../shared/layouts/portfolio_page.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_title.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../controllers/contact_controller.dart';

class ContactView extends GetView<ContactController> {
  const ContactView({super.key});

  @override
  Widget build(BuildContext context) {
    return PortfolioPage(
      child: Column(
        children: [
          const _HeroSection(),
          const _ContactSection(),
          _ContactFormSection(controller: controller),
          const _AvailabilitySection(),
          const _CallToActionSection(),
        ],
      ),
    );
  }
}

class _ContactFormSection extends StatelessWidget {
  final ContactController controller;

  const _ContactFormSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    return PageSection(
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tell Me About Your Project',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.xl),
              Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                children: [
                  SizedBox(
                    width: 360,
                    child: TextFormField(
                      controller: controller.nameController,
                      validator: controller.validateName,
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                  ),
                  SizedBox(
                    width: 360,
                    child: TextFormField(
                      controller: controller.emailController,
                      validator: controller.validateEmail,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: controller.subjectController,
                validator: controller.validateRequired,
                decoration: const InputDecoration(labelText: 'Subject'),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: controller.messageController,
                validator: controller.validateRequired,
                minLines: 5,
                maxLines: 8,
                decoration: const InputDecoration(labelText: 'Message'),
              ),
              const SizedBox(height: AppSpacing.xl),
              Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppButton(
                      label: controller.isSubmitting
                          ? 'Preparing Email...'
                          : 'Send Message',
                      icon: Icons.send_rounded,
                      onPressed: controller.isSubmitting
                          ? null
                          : controller.submit,
                    ),
                    if (controller.feedbackMessage.value.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        controller.feedbackMessage.value,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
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
    return PageSection(
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.lg,
        children: [
          _ContactCard(
            title: 'Email',
            value: AppLinks.email,
            button: 'Send Email',
            onPressed: () =>
                UrlLauncherService.openEmail(email: AppLinks.email),
          ),
          _ContactCard(
            title: 'GitHub',
            value: 'github.com/malprax',
            button: 'Visit GitHub',
            onPressed: () => UrlLauncherService.openGitHub(AppLinks.github),
          ),
          _ContactCard(
            title: 'LinkedIn',
            value: 'linkedin.com/in/aulia-sabril-7887a2337',
            button: 'Open LinkedIn',
            onPressed: () => UrlLauncherService.openLinkedIn(AppLinks.linkedin),
          ),
          _ContactCard(
            title: 'Google Scholar',
            value: 'Research publications & citations',
            button: 'View Publications',
            onPressed: () =>
                UrlLauncherService.openWebsite(AppLinks.googleScholar),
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
                AppButton(
                  label: 'Email Me',
                  onPressed: () => UrlLauncherService.openEmail(
                    email: AppLinks.email,
                    subject: 'Project inquiry',
                  ),
                ),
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
  final VoidCallback onPressed;

  const _ContactCard({
    required this.title,
    required this.value,
    required this.button,
    required this.onPressed,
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
              onPressed: onPressed,
            ),
          ],
        ),
      ),
    );
  }
}
