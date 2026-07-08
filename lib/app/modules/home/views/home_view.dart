import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/helpers/responsive_helper.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/layouts/portfolio_page.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../theme/app_spacing.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    return PortfolioPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: isMobile ? AppSpacing.xxl : AppSpacing.section),

          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Text(
              'Building Software Platforms & Intelligent Robotic Systems.',
              style: Theme.of(
                context,
              ).textTheme.displayLarge?.copyWith(fontSize: isMobile ? 40 : 64),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Text(
              'I am Aulia Sabril, a software developer, robotics researcher, and lecturer focused on Flutter platforms, interactive spatial systems, travel technology, and autonomous robotics research.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              AppButton(
                label: 'Explore Projects',
                onPressed: () => Get.toNamed(AppRoutes.projects),
              ),
              AppButton(
                label: 'Contact Me',
                variant: AppButtonVariant.secondary,
                onPressed: () => Get.toNamed(AppRoutes.contact),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.section),

          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: const [
              _StatCard(label: 'Years Experience', value: '10+'),
              _StatCard(label: 'Software Projects', value: '20+'),
              _StatCard(label: 'Research Focus', value: 'Robotics'),
            ],
          ),

          const SizedBox(height: AppSpacing.section),

          Text(
            'Featured Platforms',
            style: Theme.of(context).textTheme.headlineMedium,
          ),

          const SizedBox(height: AppSpacing.lg),

          const Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              _FeaturedCard(
                title: 'Kavela',
                description:
                    'Interactive Spatial Platform for property, layout, tenant, and booking systems.',
              ),
              _FeaturedCard(
                title: 'Haramain Platform',
                description:
                    'White-label travel and Umrah management platform for travel agencies.',
              ),
              _FeaturedCard(
                title: 'Swarm Drone Research',
                description:
                    'Multi-agent robotics research for indoor search and intelligent coordination.',
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.section),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final String title;
  final String description;

  const _FeaturedCard({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 360,
      child: AppCard(
        onTap: () => Get.toNamed(AppRoutes.projects),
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
