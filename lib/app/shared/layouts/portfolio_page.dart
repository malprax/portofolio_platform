import 'package:flutter/material.dart';

import '../widgets/gradient_background.dart';
import 'portfolio_footer.dart';
import 'portfolio_navbar.dart';

class PortfolioPage extends StatelessWidget {
  final Widget child;

  const PortfolioPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PortfolioNavbar(),

                child,

                const PortfolioFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
