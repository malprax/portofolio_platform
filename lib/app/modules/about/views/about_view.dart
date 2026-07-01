import 'package:flutter/material.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 24 : 48,
              vertical: 48,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "ABOUT ME",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),

                const SizedBox(height: 12),

                Text(
                  "Software Engineer • Robotics Researcher • Lecturer",
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizedBox(height: 40),

                Text(
                  "Hi, I'm Aulia Sabril.",
                  style: Theme.of(context).textTheme.headlineSmall,
                ),

                const SizedBox(height: 20),

                Text(
                  "I build scalable software platforms, interactive spatial systems, and intelligent robotic solutions.\n\n"
                  "My work combines software engineering, robotics research, and academic experience to create practical solutions for real-world problems.",
                  style: Theme.of(context).textTheme.bodyLarge,
                ),

                const SizedBox(height: 60),

                Text(
                  "What I Do",
                  style: Theme.of(context).textTheme.headlineSmall,
                ),

                const SizedBox(height: 24),

                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: const [
                    SkillChip("Flutter Development"),
                    SkillChip("Cross Platform Apps"),
                    SkillChip("Multi-Tenant SaaS"),
                    SkillChip("Interactive Spatial Platform"),
                    SkillChip("PocketBase"),
                    SkillChip("Robotics"),
                    SkillChip("Computer Vision"),
                    SkillChip("IoT"),
                    SkillChip("Research"),
                    SkillChip("System Architecture"),
                  ],
                ),

                const SizedBox(height: 60),

                Text(
                  "Current Focus",
                  style: Theme.of(context).textTheme.headlineSmall,
                ),

                const SizedBox(height: 24),

                const FocusCard(
                  title: "Kavela",
                  description:
                      "Interactive Spatial Platform for property, exhibitions, booking systems and visual layout management.",
                ),

                const SizedBox(height: 20),

                const FocusCard(
                  title: "Haramain Platform",
                  description:
                      "White-label travel management platform for Umrah and travel agencies.",
                ),

                const SizedBox(height: 20),

                const FocusCard(
                  title: "Swarm Drone Research",
                  description:
                      "Research on autonomous multi-agent drone systems for indoor search missions.",
                ),

                const SizedBox(height: 60),

                Text(
                  "Philosophy",
                  style: Theme.of(context).textTheme.headlineSmall,
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.white.withOpacity(.05),
                  ),
                  child: const Text(
                    "\"Build Once, Reuse Everywhere.\"",
                    style: TextStyle(
                      fontSize: 24,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 60),

                Center(
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    children: [
                      FilledButton(
                        onPressed: () {},
                        child: const Text("Download CV"),
                      ),
                      OutlinedButton(
                        onPressed: () {},
                        child: const Text("GitHub"),
                      ),
                      OutlinedButton(
                        onPressed: () {},
                        child: const Text("LinkedIn"),
                      ),
                      OutlinedButton(
                        onPressed: () {},
                        child: const Text("Email"),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SkillChip extends StatelessWidget {
  final String text;

  const SkillChip(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(text));
  }
}

class FocusCard extends StatelessWidget {
  final String title;
  final String description;

  const FocusCard({super.key, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),

            const SizedBox(height: 12),

            Text(description),
          ],
        ),
      ),
    );
  }
}
