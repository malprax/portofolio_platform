import 'package:flutter/material.dart';

class HeroDescription extends StatelessWidget {
  const HeroDescription({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: Text(
        'Flutter developer, embedded systems engineer, robotics researcher, and lecturer specializing in SaaS platforms, IoT, AI, computer vision, and autonomous systems.',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}
