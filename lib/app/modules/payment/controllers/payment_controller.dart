import 'dart:async';
import 'package:get/get.dart';
import '../../../data/models/legal_audit_log_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/payment_repository.dart';

enum PaymentStatus { pending, success, expired, failed }

class PaymentController extends GetxController {
  final PaymentRepository repository;
  PaymentController({required this.repository});

  final Rx<TransactionModel?> activeTransaction = Rx<TransactionModel?>(null);
  final paymentStatus = PaymentStatus.pending.obs;
  final remainingSeconds = (15 * 60).obs;
  final isLegalAgreed = false.obs;
  final isSubmitting = false.obs;

  final selectedTier = PricingTier.yuniorPro.obs;
  final pddiktiCodeProdi = ''.obs;

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map && args['tier'] is PricingTier) {
      selectedTier.value = args['tier'] as PricingTier;
      if (args['pddiktiCodeProdi'] != null) {
        pddiktiCodeProdi.value = args['pddiktiCodeProdi'].toString();
      }
    }
    initiateTransaction();
  }

  void initiateTransaction() async {
    isSubmitting.value = true;
    final auditLog = LegalAuditLogModel(
      termsAcceptedAt: DateTime.now(),
      termsVersion: 'v1.0-2026',
      userIpAddress: '127.0.0.1',
      disclaimerAccepted: isLegalAgreed.value,
    );

    final tx = await repository.createTierTransaction(
      tier: selectedTier.value,
      auditLog: auditLog,
      pddiktiCodeProdi: pddiktiCodeProdi.value.isNotEmpty ? pddiktiCodeProdi.value : null,
    );

    activeTransaction.value = tx;
    isSubmitting.value = false;
    _startCountdown();
  }

  void toggleLegalAgreement(bool? val) {
    isLegalAgreed.value = val ?? false;
  }

  void _startCountdown() {
    _timer?.cancel();
    remainingSeconds.value = 15 * 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
      } else {
        paymentStatus.value = PaymentStatus.expired;
        timer.cancel();
      }
    });
  }

  String get formattedTimer {
    int m = remainingSeconds.value ~/ 60;
    int s = remainingSeconds.value % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void simulatePaymentSettled() {
    paymentStatus.value = PaymentStatus.success;
    _timer?.cancel();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
