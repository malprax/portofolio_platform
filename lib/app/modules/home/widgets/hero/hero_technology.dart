import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_chip.dart';

class HeroTechnology extends StatelessWidget {
  const HeroTechnology({super.key});

  static const items = [
    'Flutter',
    'PocketBase',
    'Python',
    'ROS2',
    'OpenCV',
    'ESP32',
    'Arduino',
    'Raspberry Pi',
    'IoT',
    'AI',
    'SaaS',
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
