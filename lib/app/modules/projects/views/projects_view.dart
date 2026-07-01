import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

class ProjectsView extends StatelessWidget {
  const ProjectsView({super.key});

  @override
  Widget build(BuildContext context) {
    final projects = [
      ProjectItem(
        title: 'Kavela',
        subtitle: 'Interactive Spatial Platform',
        description:
            'A layout-based platform for property plot finder, tenant booking, seat management, exhibition maps, and interactive spatial systems.',
        tech: 'Flutter Web • GetX • Canvas Engine • PocketBase',
      ),
      ProjectItem(
        title: 'Haramain Platform',
        subtitle: 'Travel & Umrah Management Platform',
        description:
            'A white-label travel system for package management, jamaah data, seat booking, itinerary, payment tracking, and admin dashboard.',
        tech: 'Flutter • GetX • PocketBase • Realtime Data',
      ),
      ProjectItem(
        title: 'Swarm Drone Research',
        subtitle: 'Robotics & Multi-Agent Systems',
        description:
            'Research on coordinated swarm drone simulation for indoor search missions, including leader election, movement history, and mission analysis.',
        tech: 'Python • ROS • OpenCV • Simulation',
      ),
      ProjectItem(
        title: 'Retail POS System',
        subtitle: 'Point of Sale & Inventory',
        description:
            'A Flutter-based retail management system with cashier flow, menu management, transaction history, PDF reporting, and Bluetooth printing.',
        tech: 'Flutter • GetX • Firebase • PDF • Bluetooth',
      ),
    ];

    final isMobile = MediaQuery.sizeOf(context).width < 700;

    return Scaffold(
      appBar: AppBar(title: const Text('Projects')),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 24 : 80,
          vertical: 32,
        ),
        child: ListView(
          children: [
            Text(
              'Selected Projects',
              style: Theme.of(
                context,
              ).textTheme.displayLarge?.copyWith(fontSize: isMobile ? 40 : 56),
            ),
            const SizedBox(height: 16),
            Text(
              'A collection of software platforms, product experiments, and robotics research projects.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 24,
              runSpacing: 24,
              children: projects.map((project) {
                return ProjectCard(project: project);
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class ProjectItem {
  final String title;
  final String subtitle;
  final String description;
  final String tech;

  ProjectItem({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.tech,
  });
}

class ProjectCard extends StatelessWidget {
  final ProjectItem project;

  const ProjectCard({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(project.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(project.subtitle, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          Text(
            project.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          Text(
            project.tech,
            style: const TextStyle(
              color: AppTheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
