import 'dart:async';
import 'package:get/get.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/payment_repository.dart';

enum PaymentStatus { pending, success, expired, failed }

class PaymentController extends GetxController {
  final PaymentRepository repository;
  PaymentController({required this.repository});

  final Rx<TransactionModel?> activeTransaction = Rx<TransactionModel?>(null);
  final paymentStatus = PaymentStatus.pending.obs;
  final remainingSeconds = (15 * 60).obs;

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    initiateTransaction();
  }

  void initiateTransaction() async {
    final tx = await repository.createUniqueCodeTransaction(49000);
    activeTransaction.value = tx;
    _startCountdown();
  }

  void _startCountdown() {
    _timer?.cancel();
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

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
