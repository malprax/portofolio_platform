import 'package:flutter/material.dart';

import '../widgets/app_chip.dart';

class SkillChip extends StatelessWidget {
  final String label;

  const SkillChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return AppChip(label: label);
  }
}
