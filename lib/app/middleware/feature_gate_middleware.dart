import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/services/auth_service.dart';
import '../routes/app_routes.dart';

class FeatureGateMiddleware extends GetMiddleware {
  final bool isProRequired;
  final bool isB2BTaskforceRequired;
  final bool requireLogin;

  FeatureGateMiddleware({
    this.isProRequired = false,
    this.isB2BTaskforceRequired = false,
    this.requireLogin = false,
  });

  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<AuthService>()) {
      return null;
    }

    final isAuth = AuthService.to.isLoggedIn.value;

    if (requireLogin && !isAuth) {
      if (Get.key.currentState?.overlay != null) {
        Get.snackbar(
          'Login Diperlukan',
          'Silakan login terlebih dahulu untuk mengakses menu Edit Profil Dosen.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF0E1526),
          colorText: Colors.amberAccent,
          icon: const Icon(Icons.lock_outline_rounded, color: Colors.amberAccent),
          margin: const EdgeInsets.all(16),
        );
      }
      return const RouteSettings(name: AppRoutes.login);
    }

    final currentLecturer = AuthService.to.currentLecturer.value;
    final isPro = currentLecturer.isPro;

    if (isProRequired && !isPro) {
      if (Get.key.currentState?.overlay != null) {
        Get.snackbar(
          'Akses Fitur Terkunci',
          'Fitur ini membutuhkan aktivasi akun Pro / Lisensi Taskforce.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      return const RouteSettings(name: AppRoutes.payment);
    }

    if (isB2BTaskforceRequired && (currentLecturer.pddiktiCodeProdi == null || currentLecturer.pddiktiCodeProdi!.isEmpty)) {
      if (Get.key.currentState?.overlay != null) {
        Get.snackbar(
          'Lisensi Prodi Diperlukan',
          'Fitur B2B memerlukan aktivasi lisensi Taskforce Prodi.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      return const RouteSettings(name: AppRoutes.payment);
    }

    return null;
  }
}
