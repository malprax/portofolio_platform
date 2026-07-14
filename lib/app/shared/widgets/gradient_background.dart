import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;

  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 700;

    return ColoredBox(
      color: AppColors.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  left: isMobile ? -150 : -120,
                  top: isMobile ? -170 : -130,
                  child: _GlowCircle(
                    size: isMobile ? 260 : 320,
                    color: AppColors.primary.withValues(alpha: .08),
                  ),
                ),
                Positioned(
                  right: isMobile ? -170 : -110,
                  top: isMobile ? 180 : 120,
                  child: _GlowCircle(
                    size: isMobile ? 270 : 300,
                    color: Colors.indigoAccent.withValues(alpha: .065),
                  ),
                ),
                Positioned(
                  left: screenWidth * (isMobile ? .10 : .34),
                  bottom: isMobile ? -190 : -170,
                  child: _GlowCircle(
                    size: isMobile ? 300 : 340,
                    color: Colors.cyanAccent.withValues(alpha: .045),
                  ),
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}
