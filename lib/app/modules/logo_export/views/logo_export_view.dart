import 'package:flutter/material.dart';

import '../../../shared/widgets/app_logo.dart';

class LogoExportView extends StatelessWidget {
  const LogoExportView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF070B14),
      body: Center(child: AppLogo(size: 512)),
    );
  }
}
