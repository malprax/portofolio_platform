import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';

class ProjectFooter extends StatelessWidget {
  final VoidCallback onView;
  final VoidCallback? onSource;
  final VoidCallback? onDemo;

  const ProjectFooter({
    super.key,
    required this.onView,
    this.onSource,
    this.onDemo,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _ProjectAction(
          label: 'Case Study',
          icon: Icons.arrow_forward_rounded,
          onTap: onView,
          primary: true,
        ),
        if (onSource != null)
          _ProjectAction(
            label: 'Source',
            icon: Icons.code_rounded,
            onTap: onSource!,
          ),
        if (onDemo != null)
          _ProjectAction(
            label: 'Live Demo',
            icon: Icons.open_in_new_rounded,
            onTap: onDemo!,
          ),
      ],
    );
  }
}

class _ProjectAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  const _ProjectAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: primary ? AppColors.primary : AppColors.textSecondary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(
              icon,
              size: 17,
              color: primary ? AppColors.primary : AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
