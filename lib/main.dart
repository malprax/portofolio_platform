import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/core/services/analytics_service.dart';
import 'app/core/services/auth_service.dart';
import 'app/core/services/seo_service.dart';
import 'app/theme/app_theme.dart';

void main() {
  Get.put(AnalyticsService(), permanent: true);
  Get.put(SeoService(), permanent: true);
  Get.put(AuthService(), permanent: true);
  Get.find<SeoService>().updateForRoute(AppRoutes.home);
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Aulia Sabril Portfolio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      initialRoute: AppRoutes.home,
      getPages: AppPages.pages,
      routingCallback: (routing) {
        final route = routing?.current;
        if (route != null &&
            route.isNotEmpty &&
            Get.isRegistered<AnalyticsService>()) {
          Get.find<AnalyticsService>().trackScreen(route);
          if (Get.isRegistered<SeoService>()) {
            Get.find<SeoService>().updateForRoute(route);
          }
        }
      },
    );
  }
}
