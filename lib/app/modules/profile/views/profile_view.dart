import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/auth_service.dart';
import '../../../routes/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Pengaturan & Profil Portofolio Dosen'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: controller.logout,
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Banner Info Akun (Reaktif terhadap status sinkronisasi)
                _buildAccountStatusHeader(),
                const SizedBox(height: 24),

                // Form Data Pribadi (Dimulai dari Input NIDN + Satu Tombol Simpan & Sinkronkan)
                _buildAcademicDataCard(),
                const SizedBox(height: 28),

                // Template Selector
                _buildTemplateSelectorCard(),
                const SizedBox(height: 32),

                // Action Buttons
                _buildActionButtons(),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccountStatusHeader() {
    return Obx(() {
      final doc = AuthService.to.currentLecturer.value;
      final hasData = doc.nidn.isNotEmpty;
      final displayName = hasData ? doc.fullName : 'Profil Belum Disinkronkan';
      final subtitle = hasData
          ? '${doc.academicRank} • ${doc.universityName}'
          : 'Formulir kosong. Masukkan NIDN dosen Anda di bawah untuk mengisi data otomatis.';

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1526),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: hasData
                ? AppColors.primary.withValues(alpha: 0.3)
                : Colors.amber.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Obx(() {
              final photo = AuthService.to.currentLecturer.value.profilePhotoUrl;
              if (photo != null && photo.isNotEmpty) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Image.network(
                    photo,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                      child: const Icon(Icons.school_rounded, color: AppColors.primary, size: 30),
                    ),
                  ),
                );
              }
              return CircleAvatar(
                radius: 28,
                backgroundColor: hasData
                    ? AppColors.primary.withValues(alpha: 0.2)
                    : Colors.white.withValues(alpha: 0.08),
                child: Icon(
                  hasData ? Icons.school_rounded : Icons.person_outline_rounded,
                  color: hasData ? AppColors.primary : Colors.white60,
                  size: 30,
                ),
              );
            }),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: hasData
                              ? Colors.green.withValues(alpha: 0.2)
                              : Colors.amber.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: hasData ? Colors.greenAccent : Colors.amber,
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              hasData ? Icons.verified_rounded : Icons.pending_outlined,
                              color: hasData ? Colors.greenAccent : Colors.amber,
                              size: 12,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              hasData ? 'TERVERIFIKASI' : 'BELUM SINKRON',
                              style: TextStyle(
                                color: hasData ? Colors.greenAccent : Colors.amber,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white70,
                side: const BorderSide(color: AppColors.border),
              ),
              onPressed: () => Get.toNamed(AppRoutes.home),
              icon: const Icon(Icons.visibility_outlined, size: 16),
              label: const Text('Lihat Portofolio'),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAcademicDataCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1526),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Form
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.sync_alt_rounded, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sinkronisasi Pangkalan Data Dosen',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Semua data berawal dari NIDN. Masukkan NIDN di bawah lalu tekan tombol Simpan dan Sinkronkan.',
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(color: AppColors.border, height: 28),

          // ===================================================================
          // 1. INPUT NIDN DOSEN (PALING ATAS / PALING AWAL) & SATU TOMBOL
          // ===================================================================
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF131D31),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.4), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.badge_outlined, color: AppColors.primary, size: 18),
                    const SizedBox(width: 8),
                    const Text(
                      'Nomor Induk Dosen Nasional (NIDN)',
                      style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('Wajib Diisi', style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 580;

                    final nidnField = TextField(
                      controller: controller.nidnController,
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                      keyboardType: TextInputType.text,
                      onSubmitted: (_) => controller.syncAndSaveProfile(),
                      decoration: InputDecoration(
                        hintText: 'Masukkan NIDN (Bisa NIDN apa saja untuk uji coba)',
                        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 13, letterSpacing: 0),
                        filled: true,
                        fillColor: const Color(0xFF0E1526),
                        prefixIcon: const Icon(Icons.pin_rounded, color: AppColors.primary, size: 20),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: const BorderSide(color: AppColors.border)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: const BorderSide(color: AppColors.border)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
                      ),
                    );

                    final singleButton = Obx(() {
                      final isSyncing = controller.isSyncingPddikti.value;
                      return ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          elevation: 3,
                          shadowColor: AppColors.primary.withValues(alpha: 0.5),
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                        ),
                        onPressed: isSyncing ? null : controller.syncAndSaveProfile,
                        icon: isSyncing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.sync_rounded, color: Colors.white, size: 18),
                        label: Text(
                          isSyncing ? 'Menyinkronkan...' : 'Simpan dan Sinkronkan',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      );
                    });

                    if (isNarrow) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          nidnField,
                          const SizedBox(height: 12),
                          singleButton,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: nidnField),
                        const SizedBox(width: 12),
                        singleButton,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 8),
                Obx(() {
                  final last = controller.lastSyncedTime.value;
                  if (last != null) {
                    return Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          'Data berhasil ditarik & tersimpan otomatis pada ${last.hour.toString().padLeft(2, '0')}:${last.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Icon(Icons.info_outline_rounded, color: Colors.white.withValues(alpha: 0.5), size: 13),
                      const SizedBox(width: 6),
                      Text(
                        'Semua kotak di bawah ini akan terisi otomatis setelah Anda menekan tombol "Simpan dan Sinkronkan".',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ===================================================================
          // 2. MANAJEMEN FOTO DOSEN & LOGO INSTITUSI
          // ===================================================================
          const Text(
            'Pengaturan Foto Resmi Dosen & Logo Institusi',
            style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Sistem memisahkan foto resmi untuk dokumen portofolio (3:4) dan foto profil website (full badan/potret HD) agar tampilan website tetap tajam dan tidak pecah.',
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const SizedBox(height: 14),

          // A. PASFOTO FORMAL 3:4 (PORTOFOLIO & DOKUMEN BKD)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1526),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller.photoUrlController,
                  builder: (context, val, _) {
                    final photoUrl = val.text.trim();
                    return Container(
                      width: 72,
                      height: 96, // Rasio formal 3:4
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.7), width: 1.5),
                      ),
                      child: photoUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: Image.network(
                                photoUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.broken_image_rounded,
                                  color: Colors.white38,
                                  size: 28,
                                ),
                              ),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.person_pin_rounded, color: Colors.white54, size: 28),
                                SizedBox(height: 4),
                                Text(
                                  '3 x 4',
                                  style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                    );
                  },
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.badge_rounded, color: AppColors.primary, size: 16),
                          const SizedBox(width: 6),
                          const Text(
                            '1. Pasfoto Formal Dosen (Format 3:4)',
                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('Khusus Dokumen & PDF', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Keterangan Spesifikasi Ukuran Foto Dokumen
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _buildSpecBadge('Resolusi Ideal: 472 × 629 px (300 DPI / 3.5×4.5 cm)'),
                          _buildSpecBadge('Maks. 2 MB'),
                          _buildSpecBadge('Format: JPG / PNG (Latar Formal)'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller.photoUrlController,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                              decoration: InputDecoration(
                                hintText: 'https://domain.com/pasfoto-formal-3x4.jpg',
                                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 11),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                filled: true,
                                fillColor: const Color(0xFF131D31),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.border)),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.border)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Obx(() {
                            final isUp = controller.isUploadingPhoto.value;
                            return ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF131D31),
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: AppColors.primary, width: 1),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              ),
                              onPressed: isUp ? null : controller.simulateUploadPhoto,
                              icon: isUp
                                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : const Icon(Icons.file_upload_outlined, size: 16, color: AppColors.primary),
                              label: Text(isUp ? 'Memuat...' : 'Unggah 3x4', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // B. FOTO PROFIL WEBSITE (FULL BADAN / POTRET HD)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1526),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller.websitePhotoUrlController,
                  builder: (context, val, _) {
                    final photoUrl = val.text.trim();
                    return Container(
                      width: 72,
                      height: 96,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.7), width: 1.5),
                      ),
                      child: photoUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: Image.network(
                                photoUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.broken_image_rounded,
                                  color: Colors.white38,
                                  size: 28,
                                ),
                              ),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.accessibility_new_rounded, color: Colors.tealAccent, size: 28),
                                SizedBox(height: 4),
                                Text(
                                  'Full Body',
                                  style: TextStyle(color: Colors.white38, fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                    );
                  },
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.portrait_rounded, color: Colors.tealAccent, size: 16),
                          const SizedBox(width: 6),
                          const Text(
                            '2. Foto Profil Website (Full Badan / Potret HD)',
                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.teal.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('Khusus Beranda & Banner', style: TextStyle(color: Colors.tealAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Keterangan Spesifikasi Ukuran Foto Website
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _buildSpecBadge('Resolusi Ideal: 1080 × 1350 px s.d. 1200 × 1600 px (Ultra HD)'),
                          _buildSpecBadge('Maks. 5 MB'),
                          _buildSpecBadge('Format: PNG / WebP / JPG (Anti Pecah di Layar Retina)'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller.websitePhotoUrlController,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                              decoration: InputDecoration(
                                hintText: 'https://domain.com/foto-website-full-badan.png',
                                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 11),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                filled: true,
                                fillColor: const Color(0xFF131D31),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.border)),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.border)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Obx(() {
                            final isUp = controller.isUploadingWebsitePhoto.value;
                            return ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF131D31),
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.tealAccent, width: 1),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              ),
                              onPressed: isUp ? null : controller.simulateUploadWebsitePhoto,
                              icon: isUp
                                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : const Icon(Icons.file_upload_outlined, size: 16, color: Colors.tealAccent),
                              label: Text(isUp ? 'Memuat...' : 'Unggah Potret', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // C. LOGO UNIVERSITAS / INSTANSI
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1526),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller.campusLogoUrlController,
                  builder: (context, val, _) {
                    final logoUrl = val.text.trim();
                    return Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.6), width: 1.5),
                      ),
                      child: logoUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(
                                logoUrl,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.account_balance_rounded,
                                  color: Colors.amberAccent,
                                  size: 26,
                                ),
                              ),
                            )
                          : const Icon(Icons.account_balance_rounded, color: Colors.white54, size: 26),
                    );
                  },
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.account_balance_outlined, color: Colors.amberAccent, size: 16),
                          const SizedBox(width: 6),
                          const Text(
                            '3. Logo Universitas / Instansi / Akademi',
                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          _buildSpecBadge('512 × 512 px (PNG Transparan)'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: controller.campusLogoUrlController,
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                        decoration: InputDecoration(
                          hintText: 'https://domain.com/logo-universitas.png',
                          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 11),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          filled: true,
                          fillColor: const Color(0xFF131D31),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.border)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ===================================================================
          // 3. KOTAK-KOTAK DATA (MUNCUL SENDIRI DARI HASIL SINKRONISASI)
          // ===================================================================
          Row(
            children: [
              const Text(
                'Data Profil Akademik Resmi',
                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.3)),
                ),
                child: const Text('Otomatis Terisi', style: TextStyle(color: Colors.blueAccent, fontSize: 10, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Nama Lengkap & Gelar
          _buildInput(
            label: 'Nama Lengkap & Gelar Akademik',
            controller: controller.fullNameController,
            hint: 'Akan terisi otomatis setelah sinkronisasi NIDN...',
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 16),

          // Jabatan Fungsional & Universitas
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 600;
              final rankField = _buildInput(
                label: 'Jabatan Fungsional / Pangkat',
                controller: controller.academicRankController,
                hint: 'Akan terisi otomatis...',
                icon: Icons.military_tech_outlined,
              );
              final univField = _buildInput(
                label: 'Perguruan Tinggi / Universitas',
                controller: controller.universityController,
                hint: 'Akan terisi otomatis...',
                icon: Icons.account_balance_outlined,
              );

              if (isWide) {
                return Row(
                  children: [
                    Expanded(child: rankField),
                    const SizedBox(width: 16),
                    Expanded(child: univField),
                  ],
                );
              }
              return Column(
                children: [
                  rankField,
                  const SizedBox(height: 16),
                  univField,
                ],
              );
            },
          ),
          const SizedBox(height: 16),

          // Fakultas & Program Studi
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 600;
              final facultyField = _buildInput(
                label: 'Fakultas',
                controller: controller.facultyController,
                hint: 'Akan terisi otomatis...',
                icon: Icons.domain_outlined,
              );
              final prodiField = _buildInput(
                label: 'Program Studi',
                controller: controller.studyProgramController,
                hint: 'Akan terisi otomatis...',
                icon: Icons.school_outlined,
              );

              if (isWide) {
                return Row(
                  children: [
                    Expanded(child: facultyField),
                    const SizedBox(width: 16),
                    Expanded(child: prodiField),
                  ],
                );
              }
              return Column(
                children: [
                  facultyField,
                  const SizedBox(height: 16),
                  prodiField,
                ],
              );
            },
          ),
          const SizedBox(height: 16),

          // Email Kontak
          _buildInput(
            label: 'Email Kontak Dosen',
            controller: controller.emailController,
            hint: 'Akan terisi otomatis / masukkan email resmi...',
            icon: Icons.email_outlined,
          ),
          const SizedBox(height: 16),

          // Biografi Singkat & Fokus Penelitian
          _buildInput(
            label: 'Biografi Singkat & Fokus Penelitian',
            controller: controller.bioController,
            hint: 'Akan terisi otomatis ringkasan profil tridharma Anda...',
            maxLines: 3,
            icon: Icons.article_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateSelectorCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1526),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.palette_outlined, color: Colors.purpleAccent, size: 20),
              SizedBox(width: 10),
              Text('Pilihan Template Portofolio (Premium)', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Pilih gaya desain tampilan website portofolio akademik Anda:',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
          ),
          const Divider(color: AppColors.border, height: 28),

          Obx(() {
            return Row(
              children: [
                Expanded(
                  child: _buildTemplateOption(
                    id: 'cyber_dark',
                    title: 'Cyber Dark Tech',
                    subtitle: 'Nuansa tech modern, glassmorphism, & dark aesthetic',
                    tag: 'Aktif Saat Ini',
                    color: AppColors.primary,
                    isSelected: controller.selectedTemplate.value == 'cyber_dark',
                    onTap: () => controller.selectTemplate('cyber_dark'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTemplateOption(
                    id: 'classic_academic',
                    title: 'Classic Academic',
                    subtitle: 'Clean light layout, formal Dikti/kampus, fokus Tri Dharma',
                    tag: 'Format Formal',
                    color: Colors.blueAccent,
                    isSelected: controller.selectedTemplate.value == 'classic_academic',
                    onTap: () => controller.selectTemplate('classic_academic'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTemplateOption(
                    id: 'executive_modern',
                    title: 'Executive Modern',
                    subtitle: 'Desain minimalis eksklusif, tipografi serif modern',
                    tag: 'Minimalist',
                    color: Colors.amber,
                    isSelected: controller.selectedTemplate.value == 'executive_modern',
                    onTap: () => controller.selectTemplate('executive_modern'),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTemplateOption({
    required String id,
    required String title,
    required String subtitle,
    required String tag,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.12) : const Color(0xFF131D31),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isSelected ? color : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(tag, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
                if (isSelected)
                  Icon(Icons.check_circle_rounded, color: color, size: 20)
                else
                  const Icon(Icons.radio_button_unchecked_rounded, color: Colors.white30, size: 20),
              ],
            ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 11, height: 1.4)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
            side: const BorderSide(color: AppColors.border),
          ),
          onPressed: controller.clearForm,
          icon: const Icon(Icons.cleaning_services_outlined, color: Colors.white60, size: 16),
          label: const Text('Bersihkan Form', style: TextStyle(color: Colors.white70)),
        ),
        Obx(() {
          final isSaving = controller.isSaving.value;
          return ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              shadowColor: AppColors.primary.withValues(alpha: 0.5),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
            ),
            onPressed: isSaving ? null : controller.saveProfile,
            icon: isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.save_rounded, size: 18),
            label: Text(
              isSaving ? 'Menyimpan...' : 'Simpan Perubahan Profil',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildInput({
    required String label,
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white54, size: 14),
              const SizedBox(width: 6),
            ],
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 12),
            filled: true,
            fillColor: const Color(0xFF131D31),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: const BorderSide(color: AppColors.primary)),
          ),
        ),
      ],
    );
  }

  Widget _buildSpecBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w500),
      ),
    );
  }
}
