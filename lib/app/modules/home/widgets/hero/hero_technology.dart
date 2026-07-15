import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_chip.dart';

class HeroTechnology extends StatelessWidget {
  const HeroTechnology({super.key});

  static const items = [
    'Flutter',
    'Cross-Platform Systems',
    'SaaS Architecture',
    'Artificial Intelligence',
    'Computer Vision',
    'Robotics',
    'IoT & Embedded Systems',
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: items.map((e) => AppChip(label: e)).toList(),
    );
  }
}
