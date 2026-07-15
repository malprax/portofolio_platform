import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/helpers/responsive_helper.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../widgets/app_logo.dart';

class PortfolioNavbar extends StatelessWidget {
  const PortfolioNavbar({super.key});

  static const double _maxContentWidth = 1180;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = ResponsiveHelper.horizontalPadding(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableWidth =
                constraints.maxWidth - (horizontalPadding * 2);

            final useCompactNavigation = availableWidth < 850;
            final hideSubtitle = availableWidth < 430;
            final compactBrand = availableWidth < 560;

            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: AppSpacing.lg,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _Brand(
                      hideSubtitle: hideSubtitle,
                      compact: compactBrand,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  if (useCompactNavigation)
                    const _CompactNavigation()
                  else
                    const _DesktopNavigation(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  final bool hideSubtitle;
  final bool compact;

  const _Brand({required this.hideSubtitle, required this.compact});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: () {
          if (Get.currentRoute != AppRoutes.home) {
            Get.offAllNamed(AppRoutes.home);
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppLogo(size: compact ? 44 : 50),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Aulia Sabril',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: compact ? 17 : 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .1,
                      ),
                    ),
                    if (!hideSubtitle) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Lecturer • Software Engineer • Researcher',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: compact ? 12 : 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactNavigation extends StatelessWidget {
  const _CompactNavigation();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Navigation',
      icon: const Icon(
        Icons.menu_rounded,
        color: AppColors.textPrimary,
        size: 28,
      ),
      onSelected: (route) {
        if (Get.currentRoute != route) {
          Get.toNamed(route);
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: AppRoutes.projects, child: Text('Projects')),
        PopupMenuItem(value: AppRoutes.about, child: Text('About')),
        PopupMenuItem(value: AppRoutes.contact, child: Text('Contact')),
      ],
    );
  }
}

class _DesktopNavigation extends StatelessWidget {
  const _DesktopNavigation();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _NavItem(label: 'Projects', route: AppRoutes.projects),
        SizedBox(width: AppSpacing.md),
        _NavItem(label: 'About', route: AppRoutes.about),
        SizedBox(width: AppSpacing.md),
        _NavItem(label: 'Contact', route: AppRoutes.contact),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final String route;

  const _NavItem({required this.label, required this.route});

  @override
  Widget build(BuildContext context) {
    final currentRoute = Get.currentRoute;
    final isActive = currentRoute == route;

    return TextButton(
      onPressed: () {
        if (!isActive) {
          Get.toNamed(route);
        }
      },
      style: TextButton.styleFrom(
        foregroundColor: isActive ? AppColors.primary : AppColors.textSecondary,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 16,
          fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
        ),
      ),
    );
  }
}
