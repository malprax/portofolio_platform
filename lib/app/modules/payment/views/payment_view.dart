import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/transaction_model.dart';
import '../../../routes/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../controllers/payment_controller.dart';

class PaymentView extends GetView<PaymentController> {
  const PaymentView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Pembayaran & Aktivasi Lisensi Dosen'),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.paymentStatus.value == PaymentStatus.success) {
          return Center(
            child: Container(
              padding: const EdgeInsets.all(32),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              constraints: const BoxConstraints(maxWidth: 480),
              decoration: BoxDecoration(
                color: const Color(0xFF101726),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: Colors.green.withValues(alpha: 0.5)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle_rounded, color: Colors.green, size: 64),
                  const SizedBox(height: 16),
                  const Text(
                    'Pembayaran Berhasil Terverifikasi! 🎉',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Paket ${controller.selectedTier.value.displayName} telah aktif. Iklan dinonaktifkan dan fitur premium/taskforce siap digunakan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                    ),
                    onPressed: () => Get.offAllNamed(AppRoutes.home),
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    label: const Text('Kembali ke Dashboard', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
          );
        }

        if (controller.paymentStatus.value == PaymentStatus.expired) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer_off_rounded, color: Colors.redAccent, size: 64),
                const SizedBox(height: 16),
                const Text('Waktu Pembayaran Habis', style: TextStyle(color: Colors.white, fontSize: 20)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => controller.initiateTransaction(),
                  child: const Text('Buat Tagihan Baru'),
                ),
              ],
            ),
          );
        }

        final tx = controller.activeTransaction.value;
        if (tx == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFF101726),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Badge & Countdown Timer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00AED6).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFF00AED6)),
                        ),
                        child: Text(
                          controller.selectedTier.value.displayName,
                          style: const TextStyle(color: Color(0xFF00AED6), fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.timer_outlined, color: Colors.amber, size: 16),
                          const SizedBox(width: 6),
                          Text(controller.formattedTimer, style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    'Nominal Transfer Otomatis (QRIS Zero-Fee)',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${tx.totalAmount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  if (tx.uniqueCode > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        'Termasuk Kode Unik: ${tx.uniqueCode} (Wajib transfer presisi)',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),

                  const SizedBox(height: 20),

                  // QR Code Box
                  Center(
                    child: Container(
                      width: 200,
                      height: 200,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.md)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.qr_code_2_rounded, size: 130, color: Colors.black87),
                          Text(tx.invoiceNumber, style: const TextStyle(color: Colors.black54, fontSize: 9, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Mandatory Checkbox Disclaimer & Legal Agreement
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF162033),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: controller.isLegalAgreed.value ? Colors.blueAccent : AppColors.border,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: controller.isLegalAgreed.value,
                          onChanged: controller.toggleLegalAgreement,
                          activeColor: AppColors.primary,
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: RichText(
                              text: const TextSpan(
                                style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.4),
                                children: [
                                  TextSpan(text: 'Saya menyetujui '),
                                  TextSpan(text: 'Syarat Ketentuan & Legal Disclaimer', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                                  TextSpan(text: ' bahwa data Tri Dharma yang diunggah valid dan bersedia dicatat dalam Legal Audit Log.'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Tombol Simulasi Pembayaran Masuk
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: controller.isLegalAgreed.value ? AppColors.primary : Colors.grey[800],
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                    ),
                    onPressed: controller.isLegalAgreed.value ? controller.simulatePaymentSettled : null,
                    icon: const Icon(Icons.bolt_rounded, color: Colors.white),
                    label: const Text('Konfirmasi & Simulasi Pembayaran Sukses', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
