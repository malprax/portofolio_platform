import 'package:flutter/material.dart';

class ResponsiveHelper {
  ResponsiveHelper._();

  static const double mobileBreakpoint = 700;
  static const double desktopBreakpoint = 1100;
  static const double maxContentWidth = 1180;

  static bool isMobile(BuildContext context) {
    return screenWidth(context) < mobileBreakpoint;
  }

  static bool isTablet(BuildContext context) {
    final width = screenWidth(context);

    return width >= mobileBreakpoint && width < desktopBreakpoint;
  }

  static bool isDesktop(BuildContext context) {
    return screenWidth(context) >= desktopBreakpoint;
  }

  static double screenWidth(BuildContext context) {
    return MediaQuery.sizeOf(context).width;
  }

  static double horizontalPadding(BuildContext context) {
    if (isMobile(context)) {
      return 24;
    }

    if (isTablet(context)) {
      return 48;
    }

    return 80;
  }
}
