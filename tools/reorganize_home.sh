#!/usr/bin/env bash

set -euo pipefail

HOME_DIR="lib/app/modules/home"
WIDGETS_DIR="$HOME_DIR/widgets"
HOME_VIEW="$HOME_DIR/views/home_view.dart"

echo "========================================"
echo " Reorganizing Home Module"
echo "========================================"

mkdir -p \
  "$WIDGETS_DIR/featured_projects" \
  "$WIDGETS_DIR/research" \
  "$WIDGETS_DIR/technology" \
  "$WIDGETS_DIR/why_choose_me" \
  "$WIDGETS_DIR/call_to_action" \
  "$WIDGETS_DIR/process" \
  "$WIDGETS_DIR/services"

move_if_needed() {
  local source="$1"
  local destination="$2"

  if [ -f "$source" ]; then
    mv "$source" "$destination"
    echo "Moved: $source"
  elif [ -f "$destination" ]; then
    echo "Already moved: $destination"
  else
    echo "Missing: $source"
  fi
}

move_if_needed \
  "$WIDGETS_DIR/featured_projects_section.dart" \
  "$WIDGETS_DIR/featured_projects/featured_projects_section.dart"

move_if_needed \
  "$WIDGETS_DIR/research_section.dart" \
  "$WIDGETS_DIR/research/research_section.dart"

move_if_needed \
  "$WIDGETS_DIR/technology_section.dart" \
  "$WIDGETS_DIR/technology/technology_section.dart"

move_if_needed \
  "$WIDGETS_DIR/why_choose_me_section.dart" \
  "$WIDGETS_DIR/why_choose_me/why_choose_me_section.dart"

move_if_needed \
  "$WIDGETS_DIR/call_to_action_section.dart" \
  "$WIDGETS_DIR/call_to_action/call_to_action_section.dart"

python3 <<'PY'
from pathlib import Path

home_view = Path("lib/app/modules/home/views/home_view.dart")

text = home_view.read_text()

replacements = {
    "../widgets/call_to_action_section.dart":
        "../widgets/call_to_action/call_to_action_section.dart",
    "../widgets/featured_projects_section.dart":
        "../widgets/featured_projects/featured_projects_section.dart",
    "../widgets/research_section.dart":
        "../widgets/research/research_section.dart",
    "../widgets/technology_section.dart":
        "../widgets/technology/technology_section.dart",
    "../widgets/why_choose_me_section.dart":
        "../widgets/why_choose_me/why_choose_me_section.dart",
}

for old, new in replacements.items():
    text = text.replace(old, new)

home_view.write_text(text)
PY

python3 <<'PY'
from pathlib import Path

files = [
    Path("lib/app/modules/home/widgets/featured_projects/featured_projects_section.dart"),
    Path("lib/app/modules/home/widgets/research/research_section.dart"),
    Path("lib/app/modules/home/widgets/technology/technology_section.dart"),
    Path("lib/app/modules/home/widgets/why_choose_me/why_choose_me_section.dart"),
    Path("lib/app/modules/home/widgets/call_to_action/call_to_action_section.dart"),
]

for path in files:
    if not path.exists():
        continue

    text = path.read_text()

    text = text.replace("../../../routes/", "../../../../routes/")
    text = text.replace("../../../shared/", "../../../../shared/")
    text = text.replace("../../../theme/", "../../../../theme/")

    path.write_text(text)
PY

cat > "$WIDGETS_DIR/process/home_process_section.dart" <<'DART'
import 'package:flutter/material.dart';

import '../../../../shared/layouts/page_section.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/section_title.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';

class HomeProcessSection extends StatelessWidget {
  const HomeProcessSection({super.key});

  static const steps = [
    _ProcessStepData(
      number: '01',
      title: 'Understand the Problem',
      description:
          'Identify user needs, operational constraints, and the real problem that must be solved.',
      icon: Icons.search_rounded,
    ),
    _ProcessStepData(
      number: '02',
      title: 'Design the Architecture',
      description:
          'Define modules, data flow, reusable components, and a scalable technical foundation.',
      icon: Icons.account_tree_outlined,
    ),
    _ProcessStepData(
      number: '03',
      title: 'Develop the MVP',
      description:
          'Build the smallest usable product that validates the main workflow and business value.',
      icon: Icons.code_rounded,
    ),
    _ProcessStepData(
      number: '04',
      title: 'Test and Validate',
      description:
          'Verify functionality, responsiveness, data integrity, and critical user scenarios.',
      icon: Icons.fact_check_outlined,
    ),
    _ProcessStepData(
      number: '05',
      title: 'Deploy and Improve',
      description:
          'Release the product, monitor its use, and improve it based on evidence and feedback.',
      icon: Icons.rocket_launch_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return PageSection(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'How I Build',
            subtitle:
                'A practical development process that connects real problems, scalable architecture, validation, and measurable impact.',
          ),
          const SizedBox(height: AppSpacing.xxl),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth < 700
                  ? constraints.maxWidth
                  : constraints.maxWidth < 1100
                      ? (constraints.maxWidth - AppSpacing.lg) / 2
                      : (constraints.maxWidth - (AppSpacing.lg * 2)) / 3;

              return Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                children: steps
                    .map(
                      (step) => SizedBox(
                        width: itemWidth,
                        child: _ProcessStep(data: step),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProcessStep extends StatelessWidget {
  final _ProcessStepData data;

  const _ProcessStep({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: .12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  data.icon,
                  color: AppColors.primary,
                ),
              ),
              const Spacer(),
              Text(
                data.number,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            data.title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            data.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _ProcessStepData {
  final String number;
  final String title;
  final String description;
  final IconData icon;

  const _ProcessStepData({
    required this.number,
    required this.title,
    required this.description,
    required this.icon,
  });
}
DART

cat > "$WIDGETS_DIR/services/home_services_section.dart" <<'DART'
import 'package:flutter/material.dart';

import '../../../../shared/layouts/page_section.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/section_title.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';

class HomeServicesSection extends StatelessWidget {
  const HomeServicesSection({super.key});

  static const services = [
    _ServiceData(
      title: 'Flutter Applications',
      description:
          'Cross-platform mobile, web, and desktop applications with modular and maintainable architecture.',
      icon: Icons.phone_android_rounded,
    ),
    _ServiceData(
      title: 'SaaS Platforms',
      description:
          'Scalable software platforms, admin dashboards, multi-role systems, and operational workflows.',
      icon: Icons.cloud_outlined,
    ),
    _ServiceData(
      title: 'AI Integration',
      description:
          'AI assistants, tool calling, computer vision, object detection, and intelligent application features.',
      icon: Icons.auto_awesome_outlined,
    ),
    _ServiceData(
      title: 'IoT Systems',
      description:
          'Monitoring platforms, sensor integration, embedded devices, dashboards, and reporting systems.',
      icon: Icons.sensors_rounded,
    ),
    _ServiceData(
      title: 'Robotics Research',
      description:
          'Autonomous systems, swarm robotics, simulation, computer vision, and multi-agent coordination.',
      icon: Icons.precision_manufacturing_outlined,
    ),
    _ServiceData(
      title: 'Technical Collaboration',
      description:
          'MVP development, software architecture, research collaboration, documentation, and technical consulting.',
      icon: Icons.handshake_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return PageSection(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'What I Can Build',
            subtitle:
                'Software and engineering solutions for startups, organizations, educational institutions, and research teams.',
          ),
          const SizedBox(height: AppSpacing.xxl),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth < 700
                  ? constraints.maxWidth
                  : constraints.maxWidth < 1100
                      ? (constraints.maxWidth - AppSpacing.lg) / 2
                      : (constraints.maxWidth - (AppSpacing.lg * 2)) / 3;

              return Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                children: services
                    .map(
                      (service) => SizedBox(
                        width: itemWidth,
                        child: _ServiceCard(data: service),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final _ServiceData data;

  const _ServiceCard({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            data.icon,
            size: 34,
            color: AppColors.primary,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            data.title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            data.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _ServiceData {
  final String title;
  final String description;
  final IconData icon;

  const _ServiceData({
    required this.title,
    required this.description,
    required this.icon,
  });
}
DART

touch \
  "$WIDGETS_DIR/featured_projects/featured_project_card.dart" \
  "$WIDGETS_DIR/featured_projects/featured_project_preview.dart" \
  "$WIDGETS_DIR/research/research_card.dart" \
  "$WIDGETS_DIR/technology/technology_category.dart" \
  "$WIDGETS_DIR/why_choose_me/why_choose_me_card.dart"

dart format "$HOME_DIR"

echo
echo "========================================"
echo " Reorganization finished"
echo "========================================"
echo
find "$HOME_DIR" -maxdepth 4 -type f | sort
