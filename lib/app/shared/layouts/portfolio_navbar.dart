import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';

class PortfolioNavbar extends StatelessWidget {
  const PortfolioNavbar({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 700;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        children: [
          InkWell(
            onTap: () => Get.offAllNamed(AppRoutes.home),
            child: const Text(
              'AULIA SABRIL',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2),
            ),
          ),
          const Spacer(),
          if (!isMobile) ...[
            _NavItem(label: 'Projects', route: AppRoutes.projects),
            _NavItem(label: 'About', route: AppRoutes.about),
            _NavItem(label: 'Contact', route: AppRoutes.contact),
          ] else
            PopupMenuButton<String>(
              onSelected: (route) => Get.toNamed(route),
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: AppRoutes.projects,
                  child: Text('Projects'),
                ),
                PopupMenuItem(value: AppRoutes.about, child: Text('About')),
                PopupMenuItem(value: AppRoutes.contact, child: Text('Contact')),
              ],
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final String route;

  const _NavItem({required this.label, required this.route});

  @override
  Widget build(BuildContext context) {
    return TextButton(onPressed: () => Get.toNamed(route), child: Text(label));
  }
}
