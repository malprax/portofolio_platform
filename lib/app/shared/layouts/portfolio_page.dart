import 'package:flutter/material.dart';

import '../../core/helpers/responsive_helper.dart';
import 'portfolio_footer.dart';
import 'portfolio_navbar.dart';

class PortfolioPage extends StatelessWidget {
  final Widget child;

  const PortfolioPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final padding = ResponsiveHelper.horizontalPadding(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveHelper.maxContentWidth,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: padding),
              child: Column(
                children: [
                  const PortfolioNavbar(),
                  Expanded(child: SingleChildScrollView(child: child)),
                  const PortfolioFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
