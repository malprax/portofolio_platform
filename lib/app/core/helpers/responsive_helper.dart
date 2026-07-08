import 'package:flutter/material.dart';

class ResponsiveHelper {
  static bool isMobile(BuildContext context) {
    return MediaQuery.sizeOf(context).width < 700;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= 700 && width < 1100;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= 1100;
  }

  static double horizontalPadding(BuildContext context) {
    if (isMobile(context)) return 24;
    if (isTablet(context)) return 48;
    return 80;
  }

  static double maxContentWidth = 1180;
}
