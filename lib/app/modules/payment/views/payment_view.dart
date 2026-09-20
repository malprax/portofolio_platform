import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/payment_controller.dart';

class PaymentView extends GetView<PaymentController> {
  const PaymentView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran Portofolio Pro')),
      body: Obx(() {
        if (controller.paymentStatus.value == PaymentStatus.success) {
          return const Center(child: Text('Pembayaran Berhasil! 🎉'));
        }
        if (controller.paymentStatus.value == PaymentStatus.expired) {
          return const Center(child: Text('Waktu Pembayaran Habis'));
        }

        final tx = controller.activeTransaction.value;
        if (tx == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Text('Selesaikan Pembayaran Dalam: ${controller.formattedTimer}'),
              const SizedBox(height: 20),
              Text(
                'Total: Rp ${tx.totalAmount.toInt()}',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text('Kode Unik: ${tx.uniqueCode} (Transfer Harus Pas)'),
            ],
          ),
        );
      }),
    );
  }
}
