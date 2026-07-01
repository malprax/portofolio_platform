import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../theme/app_theme.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 700;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 24 : 80,
            vertical: 32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Navbar(),
              const Spacer(),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Text(
                  'Building Software Platforms & Intelligent Robotic Systems.',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: isMobile ? 40 : 64,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Text(
                  'I am Aulia Sabril, a software developer, robotics researcher, and lecturer focused on Flutter platforms, interactive spatial systems, travel technology, and autonomous robotics research.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: 36),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  ElevatedButton(
                    onPressed: () => Get.toNamed(AppRoutes.projects),
                    child: const Text('Explore Projects'),
                  ),
                  OutlinedButton(
                    onPressed: () => Get.toNamed(AppRoutes.contact),
                    child: const Text('Contact Me'),
                  ),
                ],
              ),
              const Spacer(),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: const [
                  _StatCard(label: 'Years Experience', value: '10+'),
                  _StatCard(label: 'Software Projects', value: '20+'),
                  _StatCard(label: 'Research Focus', value: 'Robotics'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Navbar extends StatelessWidget {
  const _Navbar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'AULIA SABRIL',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2),
        ),
        const Spacer(),
        TextButton(
          onPressed: () => Get.toNamed(AppRoutes.projects),
          child: const Text('Projects'),
        ),
        TextButton(
          onPressed: () => Get.toNamed(AppRoutes.about),
          child: const Text('About'),
        ),
        TextButton(
          onPressed: () => Get.toNamed(AppRoutes.contact),
          child: const Text('Contact'),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
