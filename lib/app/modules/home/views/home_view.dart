import 'package:flutter/material.dart';

import '../../../shared/layouts/page_section.dart';
import '../../../shared/layouts/portfolio_page.dart';
import '../widgets/call_to_action/call_to_action_section.dart';
import '../widgets/featured_projects/featured_projects_section.dart';
import '../widgets/hero/hero_section.dart';
import '../widgets/hero/hero_statistics.dart';
import '../widgets/process/home_process_section.dart';
import '../widgets/research/research_section.dart';
import '../widgets/services/home_services_section.dart';
import '../widgets/technology/technology_section.dart';
import '../widgets/why_choose_me/why_choose_me_section.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return const PortfolioPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroSection(),

          PageSection(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: HeroStatistics(),
          ),

          FeaturedProjectsSection(),

          HomeProcessSection(),

          TechnologySection(),

          HomeServicesSection(),

          ResearchSection(),

          WhyChooseMeSection(),

          CallToActionSection(),
        ],
      ),
    );
  }
}
