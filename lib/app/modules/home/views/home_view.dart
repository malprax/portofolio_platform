import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/layouts/page_section.dart';
import '../../../shared/layouts/portfolio_page.dart';
import '../controllers/home_controller.dart';
import '../widgets/call_to_action/call_to_action_section.dart';
import '../widgets/featured_projects/featured_projects_section.dart';
import '../widgets/hero/hero_section.dart';
import '../widgets/hero/hero_statistics.dart';
import '../widgets/pddikti/pddikti_sync_section.dart';
import '../widgets/publications/publications_section.dart';
import '../widgets/research/research_section.dart';
import '../widgets/teaching/teaching_section.dart';

class HomeView extends GetView<HomeController> {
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

          PddiktiSyncSection(),

          ResearchSection(),

          FeaturedProjectsSection(),

          PublicationsSection(),

          TeachingSection(),

          CallToActionSection(),
        ],
      ),
    );
  }
}
