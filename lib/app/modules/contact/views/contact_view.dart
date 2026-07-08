import 'package:flutter/material.dart';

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
    return PortfolioPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xxl),

          const SectionTitle(
            title: 'Contact',
            subtitle:
                'Let’s discuss software platforms, Flutter development, robotics research, or collaboration opportunities.',
          ),

          const SizedBox(height: AppSpacing.xxl),

          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.lg,
            children: const [
              _ContactCard(
                title: 'Email',
                value: 'kingmalprax@gmail.com',
                actionLabel: 'Send Email',
              ),
              _ContactCard(
                title: 'GitHub',
                value: 'github.com/malprax',
                actionLabel: 'Open GitHub',
              ),
              _ContactCard(
                title: 'LinkedIn',
                value: 'https://www.linkedin.com/in/aulia-sabril-7887a2337/',
                actionLabel: 'Open LinkedIn',
              ),
              _ContactCard(
                title: 'Google Scholar',
                value: 'Research publications and citations',
                actionLabel: 'Open Scholar',
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.section),

          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available For',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Flutter development, MVP building, SaaS platform architecture, interactive layout systems, travel technology, robotics simulation, and research collaboration.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.section),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final String title;
  final String value;
  final String actionLabel;

  const _ContactCard({
    required this.title,
    required this.value,
    required this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 360,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: actionLabel,
              variant: AppButtonVariant.secondary,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
