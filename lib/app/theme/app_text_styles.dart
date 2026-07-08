import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  static const display = TextStyle(
    fontSize: 56,
    height: 1.05,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  static const headline = TextStyle(
    fontSize: 36,
    height: 1.15,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const title = TextStyle(
    fontSize: 22,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const body = TextStyle(
    fontSize: 17,
    height: 1.6,
    color: AppColors.textSecondary,
  );

  static const caption = TextStyle(
    fontSize: 14,
    height: 1.4,
    color: AppColors.textSecondary,
  );
}
