import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/transaction_model.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../controllers/landing_controller.dart';

class LandingView extends GetView<LandingController> {
  const LandingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(size: 32),
            const SizedBox(width: 10),
            Text(controller.title.value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: controller.goToLivePortfolio,
            child: const Text('Lihat Demo Live', style: TextStyle(color: Colors.white70)),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Get.toNamed(AppRoutes.login),
            child: const Text('Masuk Dosen', style: TextStyle(color: Colors.white)),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Hero Section
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                        ),
                        child: const Text(
                          '🚀 Platform Portofolio & Akreditasi Tri Dharma Dosen Terintegrasi',
                          style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Bangun Portofolio Akademik Modern\n& Siap Audit Akreditasi Borang Prodi',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800, height: 1.2),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Sinkronisasi data PDDikti otomatis, generator CV PDF multi-template, dan agregator bundle NIDN untuk Taskforce Akreditasi.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 15),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 48),

                // Pricing Tables (4 Tiers)
                const Text(
                  'Pilihan Paket Dosen & Taskforce Akreditasi Prodi',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Transparan, tanpa biaya langganan tersembunyi, pembayaran instan QRIS Zero-Fee.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13),
                ),
                const SizedBox(height: 32),

                // Grid 4 Tiers
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isMobile = constraints.maxWidth < 768;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      alignment: WrapAlignment.center,
                      children: [
                        _buildPricingCard(
                          title: 'GRATIS',
                          price: 'Rp 0',
                          period: 'Selamanya',
                          features: ['Subdomain portofolio publik', 'Watermark platform', 'Template Cyber Dark', 'Iklan basic tampil'],
                          ctaText: 'Gunakan Gratis',
                          isFeatured: false,
                          onTap: () => controller.selectTierAndOrder(PricingTier.gratis),
                          width: isMobile ? double.infinity : 245,
                        ),
                        _buildPricingCard(
                          title: 'YUNIOR PRO',
                          price: 'Rp 49.000',
                          period: 'Beli Putus (Lifetime)',
                          features: ['Tanpa Watermark', 'Export CV PDF Serdos/BKD', 'Bebas Iklan 100%', 'Akses Template Premium'],
                          ctaText: 'Beli via GoPay (Populer)',
                          isFeatured: true,
                          onTap: () => controller.selectTierAndOrder(PricingTier.yuniorPro),
                          width: isMobile ? double.infinity : 245,
                        ),
                        _buildPricingCard(
                          title: 'SENIOR PRO',
                          price: 'Rp 399.000',
                          period: 'per tahun',
                          features: ['Custom Domain (.id / .com)', 'Auto-SSL & High Speed CDN', 'Sinkronisasi PDDikti realtime', 'Prioritas Dukungan Teknis'],
                          ctaText: 'Pilih Senior Pro',
                          isFeatured: false,
                          onTap: () => controller.selectTierAndOrder(PricingTier.seniorPro),
                          width: isMobile ? double.infinity : 245,
                        ),
                        _buildPricingCard(
                          title: 'TASKFORCE PRODI',
                          price: 'Rp 149.000',
                          period: '3 Bulan (Siklus Akreditasi)',
                          features: ['Terkunci 1 Kode Prodi PDDikti', 'Maksimal 15 Dosen Homebase', 'Export Bundle CV Tri Dharma', 'Tersedia opsi 6 bulan (Rp 249rb)'],
                          ctaText: 'Aktivasi Prodi B2B',
                          isFeatured: false,
                          onTap: () => controller.selectTierAndOrder(PricingTier.taskforceProdi3M),
                          width: isMobile ? double.infinity : 245,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPricingCard({
    required String title,
    required String price,
    required String period,
    required List<String> features,
    required String ctaText,
    required bool isFeatured,
    required VoidCallback onTap,
    required double width,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1526),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isFeatured ? AppColors.primary : AppColors.border,
          width: isFeatured ? 2 : 1,
        ),
        boxShadow: isFeatured
            ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.15), blurRadius: 20, offset: const Offset(0, 10))]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isFeatured)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(4)),
              child: const Text('PALING DIMINATI DOSEN', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
            ),
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          Text(price, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          Text(period, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11)),
          const Divider(color: AppColors.border, height: 24),
          ...features.map((f) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 14),
                const SizedBox(width: 8),
                Expanded(child: Text(f, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 11))),
              ],
            ),
          )),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isFeatured ? AppColors.primary : const Color(0xFF1E293B),
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            onPressed: onTap,
            child: Text(ctaText, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
