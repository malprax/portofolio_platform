import 'package:flutter/material.dart';

import '../../../../data/models/project_model.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import 'project_badge.dart';
import 'project_footer.dart';
import 'project_technology_wrap.dart';
import 'project_thumbnail.dart';

class ProjectCard extends StatefulWidget {
  final ProjectModel project;
  final VoidCallback onTap;
  final VoidCallback? onSourceTap;
  final VoidCallback? onDemoTap;

  const ProjectCard({
    super.key,
    required this.project,
    required this.onTap,
    this.onSourceTap,
    this.onDemoTap,
  });

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final project = widget.project;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() {
          _hovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _hovered = false;
        });
      },
      child: AnimatedScale(
        scale: _hovered ? 1.012 : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: AppCard(
          onTap: widget.onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProjectThumbnail(project: project, hovered: _hovered),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  ProjectBadge(label: project.category),
                  ProjectBadge(label: project.status),
                  if (project.year > 0)
                    ProjectBadge(label: project.year.toString()),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                project.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (project.subtitle.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  project.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (project.shortDescription.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  project.shortDescription,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
              if (project.technologies.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                ProjectTechnologyWrap(technologies: project.technologies),
              ],
              const SizedBox(height: AppSpacing.lg),
              ProjectFooter(
                onView: widget.onTap,
                onSource: widget.onSourceTap,
                onDemo: widget.onDemoTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
