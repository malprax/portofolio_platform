import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 52});

  @override
  Widget build(BuildContext context) {
    final fontSize = size * .38;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF111827),
        border: Border.all(color: const Color(0xFF63C5FF), width: size * .043),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: .20),
            blurRadius: 22,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: size * .18,
            left: size * .20,
            child: Container(
              width: size * .16,
              height: size * .16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .08),
              ),
            ),
          ),
          Positioned(
            bottom: size * .20,
            right: size * .18,
            child: Container(
              width: size * .08,
              height: size * .08,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .05),
              ),
            ),
          ),
          Center(
            child: Container(
              width: size * .82,
              height: size * .82,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: .018),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'A',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w900,
                      height: 1,
                      letterSpacing: .15,
                    ),
                  ),
                  TextSpan(
                    text: 'S',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w900,
                      height: 1,
                      letterSpacing: .15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
