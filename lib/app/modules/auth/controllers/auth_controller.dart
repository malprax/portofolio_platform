import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/auth_service.dart';
import '../../../routes/app_routes.dart';

enum OrderStep { inputData, payGoPay, success }

class AuthController extends GetxController {
  // Login State
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();
  final isLoginLoading = false.obs;
  final loginErrorMessage = ''.obs;

  // Register / Order State
  final regNameController = TextEditingController();
  final regEmailController = TextEditingController();
  final regNidnController = TextEditingController();
  final regUnivController = TextEditingController();
  final regProdiController = TextEditingController();

  final orderStep = OrderStep.inputData.obs;
  final isOrderLoading = false.obs;
  final orderErrorMessage = ''.obs;

  final uniqueCode = 142.obs;
  final totalPayment = (49000 + 142).obs;
  final remainingSeconds = (15 * 60).obs;
  Timer? _countdownTimer;

  @override
  void onInit() {
    super.onInit();
    // Default demo values for quick testing
    loginEmailController.text = 'aulia.sabril@lecturer.ac.id';
    loginPasswordController.text = 'password123';

    regUnivController.text = 'Universitas Indonesia';
    regProdiController.text = 'Ilmu Komputer';
  }

  void login() {
    loginErrorMessage.value = '';
    final email = loginEmailController.text.trim();
    final password = loginPasswordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      loginErrorMessage.value = 'Email dan password tidak boleh kosong.';
      return;
    }

    isLoginLoading.value = true;
    Future.delayed(const Duration(milliseconds: 600), () {
      final success = AuthService.to.login(email, password);
      isLoginLoading.value = false;

      if (success) {
        Get.offAllNamed(AppRoutes.profile);
        Get.snackbar(
          'Login Berhasil',
          'Selamat datang, ${AuthService.to.currentLecturer.value.fullName}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withValues(alpha: 0.9),
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
        );
      } else {
        loginErrorMessage.value = 'Email atau kata sandi tidak sesuai.';
      }
    });
  }

  void quickLoginOwner() {
    loginEmailController.text = 'aulia.sabril@lecturer.ac.id';
    loginPasswordController.text = 'owner123';
    AuthService.to.loginAsOwner();
    Get.offAllNamed(AppRoutes.profile);
    Get.snackbar(
      'Login Owner Berhasil',
      'Masuk sebagai Aulia Sabril, S.Kom., M.T.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.cyan.withValues(alpha: 0.9),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
    );
  }

  void proceedToPayment() {
    orderErrorMessage.value = '';
    if (regNameController.text.trim().isEmpty ||
        regEmailController.text.trim().isEmpty ||
        regNidnController.text.trim().isEmpty) {
      orderErrorMessage.value = 'Mohon lengkapi Nama, Email, dan NIDN Anda.';
      return;
    }

    // Generate random unique code for GoPay
    final code = 100 + (DateTime.now().millisecondsSinceEpoch % 899);
    uniqueCode.value = code;
    totalPayment.value = 49000 + code;
    orderStep.value = OrderStep.payGoPay;

    _startTimer();
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    remainingSeconds.value = 15 * 60;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
      } else {
        timer.cancel();
      }
    });
  }

  String get formattedTimer {
    int m = remainingSeconds.value ~/ 60;
    int s = remainingSeconds.value % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void simulatePaymentSuccess() {
    isOrderLoading.value = true;
    _countdownTimer?.cancel();

    Future.delayed(const Duration(milliseconds: 1000), () {
      isOrderLoading.value = false;
      orderStep.value = OrderStep.success;

      // Automatically register and activate
      AuthService.to.registerAndActivateNewLecturer(
        fullName: regNameController.text.trim(),
        email: regEmailController.text.trim(),
        nidn: regNidnController.text.trim(),
        universityName: regUnivController.text.trim(),
        studyProgram: regProdiController.text.trim(),
      );
    });
  }

  @override
  void onClose() {
    _countdownTimer?.cancel();
    loginEmailController.dispose();
    loginPasswordController.dispose();
    regNameController.dispose();
    regEmailController.dispose();
    regNidnController.dispose();
    regUnivController.dispose();
    regProdiController.dispose();
    super.onClose();
  }
}
