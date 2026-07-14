import 'package:flutter/material.dart';
import 'package:portofolio_platform/app/core/helpers/responsive_helper.dart';

import '../../theme/app_spacing.dart';

class PageSection extends StatelessWidget {
  final Widget child;

  /// Padding tambahan atau pengganti.
  ///
  /// Jika nilai kiri atau kanan adalah 0, PageSection tetap menggunakan
  /// horizontal padding responsif agar seluruh section sejajar.
  final EdgeInsetsGeometry? padding;

  /// Gunakan false hanya jika sebuah section memang harus memenuhi
  /// seluruh lebar layar tanpa padding horizontal.
  final bool applyHorizontalPadding;

  final double maxWidth;

  const PageSection({
    super.key,
    required this.child,
    this.padding,
    this.applyHorizontalPadding = true,
    this.maxWidth = ResponsiveHelper.maxContentWidth,
  });

  @override
  Widget build(BuildContext context) {
    final responsiveHorizontalPadding = ResponsiveHelper.horizontalPadding(
      context,
    );

    final resolvedPadding = padding?.resolve(Directionality.of(context));

    final effectivePadding = EdgeInsets.only(
      left: _resolveHorizontalPadding(
        customValue: resolvedPadding?.left,
        responsiveValue: responsiveHorizontalPadding,
      ),
      right: _resolveHorizontalPadding(
        customValue: resolvedPadding?.right,
        responsiveValue: responsiveHorizontalPadding,
      ),
      top: resolvedPadding?.top ?? AppSpacing.section,
      bottom: resolvedPadding?.bottom ?? AppSpacing.section,
    );

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: effectivePadding, child: child),
      ),
    );
  }

  double _resolveHorizontalPadding({
    required double? customValue,
    required double responsiveValue,
  }) {
    if (!applyHorizontalPadding) {
      return customValue ?? 0;
    }

    if (customValue == null || customValue == 0) {
      return responsiveValue;
    }

    return customValue;
  }
}
