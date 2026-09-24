import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/services/auth_service.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../widgets/app_logo.dart';
import 'page_container.dart';

class PortfolioNavbar extends StatelessWidget {
  final bool hideSubtitle;
  final bool compact;

  const PortfolioNavbar({
    super.key,
    this.hideSubtitle = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: .85),
      ),
      child: PageContainer(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 820;

            return SizedBox(
              height: 60,
              child: Row(
                children: [
                  Expanded(
                    child: _Brand(
                      hideSubtitle: hideSubtitle || isMobile,
                      compact: compact || isMobile,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  if (isMobile)
                    const _CompactNavigation()
                  else
                    const _DesktopNavigation(),
                ],
              ),
            );
          },
        ),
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
    final hasAuth = Get.isRegistered<AuthService>();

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
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppLogo(size: compact ? 38 : 42),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasAuth)
                      Obx(() {
                        final name = AuthService.to.currentLecturer.value.fullName;
                        return Text(
                          name.isNotEmpty ? name : 'Aulia Sabril',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: compact ? 16 : 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: .1,
                          ),
                        );
                      })
                    else
                      Text(
                        'Aulia Sabril',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: compact ? 16 : 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .1,
                        ),
                      ),
                    if (!hideSubtitle) ...[
                      const SizedBox(height: AppSpacing.xs),
                      if (hasAuth)
                        Obx(() {
                          final doc = AuthService.to.currentLecturer.value;
                          final subtitle = '${doc.academicRank} • ${doc.universityName}';
                          return Text(
                            doc.universityName.isNotEmpty ? subtitle : 'Lecturer • Software Engineer • Researcher',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: compact ? 11 : 13,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        })
                      else
                        Text(
                          'Lecturer • Software Engineer • Researcher',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: compact ? 11 : 13,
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
    final isAuth = Get.isRegistered<AuthService>() && AuthService.to.isLoggedIn.value;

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
      itemBuilder: (context) {
        return [
          const PopupMenuItem(value: AppRoutes.projects, child: Text('Projects')),
          const PopupMenuItem(value: AppRoutes.about, child: Text('About')),
          const PopupMenuItem(value: AppRoutes.contact, child: Text('Contact')),
          PopupMenuItem(
            value: isAuth ? AppRoutes.profile : AppRoutes.login,
            child: Row(
              children: [
                Icon(
                  isAuth ? Icons.manage_accounts_rounded : Icons.login_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  isAuth ? 'Profil Dosen' : 'Login Dosen',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ];
      },
    );
  }
}

class _DesktopNavigation extends StatelessWidget {
  const _DesktopNavigation();

  Widget _buildAuthButton(bool isAuth) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: isAuth ? AppColors.primary : const Color(0xFF131D31),
        foregroundColor: Colors.white,
        side: isAuth ? null : const BorderSide(color: AppColors.primary, width: 1),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: () => Get.toNamed(isAuth ? AppRoutes.profile : AppRoutes.login),
      icon: Icon(isAuth ? Icons.manage_accounts_rounded : Icons.login_rounded, size: 15),
      label: Text(
        isAuth ? 'Profil Dosen' : 'Login Dosen',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasAuth = Get.isRegistered<AuthService>();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _NavItem(label: 'Projects', route: AppRoutes.projects),
        const SizedBox(width: AppSpacing.sm),
        const _NavItem(label: 'About', route: AppRoutes.about),
        const SizedBox(width: AppSpacing.sm),
        const _NavItem(label: 'Contact', route: AppRoutes.contact),
        const SizedBox(width: AppSpacing.md),

        // Tombol Autentikasi / Profil Dosen
        if (hasAuth)
          Obx(() {
            final isAuth = AuthService.to.isLoggedIn.value;
            return _buildAuthButton(isAuth);
          })
        else
          _buildAuthButton(false),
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
          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          fontSize: 14,
        ),
      ),
    );
  }
}
