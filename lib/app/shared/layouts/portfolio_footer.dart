import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/services/auth_service.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';

class PortfolioFooter extends StatelessWidget {
  const PortfolioFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final hasAuth = Get.isRegistered<AuthService>();

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF070B14),
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xxxl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. BAGIAN KHUSUS: Beli Portofolio Dosen (Komersial GoPay / Pro)
                _buildCommercialPurchaseCard(),
                const SizedBox(height: AppSpacing.xxxl),

                // 2. BAGIAN UTAMA: Identitas Dosen Pemilik Website
                if (hasAuth)
                  Obx(() => _buildLecturerIdentity(AuthService.to.currentLecturer.value))
                else
                  _buildDefaultLecturerIdentity(),

                const SizedBox(height: AppSpacing.xxl),
                const Divider(color: AppColors.border),
                const SizedBox(height: AppSpacing.lg),

                // 3. BAGIAN BAWAH: Copyright & Tech Stack
                if (hasAuth)
                  Obx(() {
                    final name = AuthService.to.currentLecturer.value.fullName;
                    final displayName = name.isNotEmpty ? name : 'Aulia Sabril, S.T., M.T.';
                    return _buildCopyrightRow(displayName);
                  })
                else
                  _buildCopyrightRow('Aulia Sabril, S.T., M.T.'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Kartu Pembelian Portofolio Dosen (Hanya di Footer)
  Widget _buildCommercialPurchaseCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0F1A30),
            AppColors.primary.withValues(alpha: 0.12),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 768;

          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF00AED6).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFF00AED6).withValues(alpha: 0.5)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.workspace_premium_rounded, size: 14, color: Color(0xFF00AED6)),
                    SizedBox(width: 6),
                    Text(
                      'PLATFORM WEBSITE RESMI DOSEN INDONESIA',
                      style: TextStyle(
                        color: Color(0xFF00AED6),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Ingin Memiliki Website Portofolio & Tridharma Otomatis Seperti Ini?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tarik seluruh data NIDN dari PDDikti secara otomatis, buat cetak dokumen PDF BKD/Serdos sekali klik, dan miliki website akademik elegan dengan nama domain Anda sendiri.',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 14),
              const Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _FeatureChip(icon: Icons.sync_rounded, label: 'Sinkronisasi Otomatis PDDikti'),
                  _FeatureChip(icon: Icons.picture_as_pdf_rounded, label: 'Print Preview PDF BKD & CV'),
                  _FeatureChip(icon: Icons.offline_bolt_rounded, label: 'Offline-First Hive & PocketBase'),
                  _FeatureChip(icon: Icons.qr_code_2_rounded, label: 'Aktivasi Instan GoPay / QRIS'),
                ],
              ),
            ],
          );

          final purchaseButton = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: isWide ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00AED6),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                  elevation: 6,
                ),
                onPressed: () => Get.toNamed(AppRoutes.payment),
                icon: const Icon(Icons.flash_on_rounded, size: 18),
                label: const Text(
                  'Beli Portofolio Dosen (GoPay)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Mulai Rp 49.000 • Langsung Aktif',
                style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w500),
              ),
            ],
          );

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: content),
                const SizedBox(width: 24),
                purchaseButton,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              content,
              const SizedBox(height: 20),
              purchaseButton,
            ],
          );
        },
      ),
    );
  }

  /// Identitas Dosen Pemilik Website
  Widget _buildLecturerIdentity(dynamic lecturer) {
    final fullName = lecturer.fullName.isNotEmpty ? lecturer.fullName : 'Aulia Sabril, S.T., M.T.';
    final university = lecturer.universityName.isNotEmpty ? lecturer.universityName : 'Universitas Negeri Makassar';
    final studyProgram = lecturer.studyProgram.isNotEmpty ? lecturer.studyProgram : 'Pendidikan Vokasional Mekatronika';
    final faculty = lecturer.faculty.isNotEmpty ? lecturer.faculty : 'Fakultas Teknik';
    final rank = lecturer.academicRank.isNotEmpty ? lecturer.academicRank : 'Lektor';
    final nidn = lecturer.nidn.isNotEmpty ? lecturer.nidn : '0926048503';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 768;

        final lecturerInfo = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
                  ),
                  child: const Icon(Icons.school_rounded, color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$rank • $studyProgram',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '$faculty • $university (NIDN: $nidn)',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        );

        final navLinks = Wrap(
          spacing: 16,
          runSpacing: 10,
          children: [
            _FooterNavLink(label: 'Beranda', route: AppRoutes.home),
            _FooterNavLink(label: 'Proyek Riset', route: AppRoutes.projects),
            _FooterNavLink(label: 'Profil Akademik', route: AppRoutes.about),
            _FooterNavLink(label: 'Cetak Dokumen PDF', route: AppRoutes.cvGenerator),
            _FooterNavLink(label: 'Hubungi Dosen', route: AppRoutes.contact),
          ],
        );

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 6, child: lecturerInfo),
              const SizedBox(width: 20),
              Expanded(flex: 5, child: Align(alignment: Alignment.centerRight, child: navLinks)),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            lecturerInfo,
            const SizedBox(height: 16),
            navLinks,
          ],
        );
      },
    );
  }

  Widget _buildDefaultLecturerIdentity() {
    return _buildLecturerIdentity(AuthService.defaultOwner);
  }

  Widget _buildCopyrightRow(String lecturerName) {
    final year = DateTime.now().year;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 768;

        final copyrightText = Text(
          '© $year $lecturerName. All Rights Reserved.',
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        );

        const techText = Text(
          'Platform Portofolio Terverifikasi PDDikti Kemdiktisaintek RI',
          style: TextStyle(color: Colors.white38, fontSize: 11),
        );

        if (isWide) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: copyrightText),
              const SizedBox(width: 16),
              Flexible(child: techText),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            copyrightText,
            const SizedBox(height: 6),
            techText,
          ],
        );
      },
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.greenAccent),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _FooterNavLink extends StatelessWidget {
  final String label;
  final String route;

  const _FooterNavLink({required this.label, required this.route});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (Get.currentRoute != route) {
          Get.toNamed(route);
        }
      },
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
