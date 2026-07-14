import 'package:flutter/material.dart';

import '../../../../shared/layouts/page_section.dart';
import '../../../../theme/app_spacing.dart';
import 'hero_actions.dart';
import 'hero_badge.dart';
import 'hero_description.dart';
import 'hero_heading.dart';
import 'hero_showcase.dart';
import 'hero_technology.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return PageSection(
      padding: const EdgeInsets.only(
        top: AppSpacing.xxl,
        bottom: AppSpacing.xl,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 900;

          if (!isDesktop) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeroContent(),
                SizedBox(height: AppSpacing.xxl),
                Align(
                  alignment: Alignment.center,
                  child: HeroShowcase(maxWidth: 520),
                ),
              ],
            );
          }

          return const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: _HeroContent()),
              SizedBox(width: AppSpacing.xxl),
              Expanded(
                flex: 5,
                child: Align(
                  alignment: Alignment.topRight,
                  child: HeroShowcase(maxWidth: 420),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeroContent extends StatelessWidget {
  const _HeroContent();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeroBadge(),
        SizedBox(height: AppSpacing.lg),
        HeroHeading(),
        SizedBox(height: AppSpacing.lg),
        HeroDescription(),
        SizedBox(height: AppSpacing.xl),
        HeroTechnology(),
        SizedBox(height: AppSpacing.xl),
        HeroActions(),
      ],
    );
  }
}
