import 'package:flutter/material.dart';
import 'package:portofolio_platform/app/modules/home/widgets/hero/hero_statistics.dart';

import '../../../shared/layouts/page_section.dart';

class StatisticsSection extends StatelessWidget {
  const StatisticsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageSection(child: HeroStatistics());
  }
}
