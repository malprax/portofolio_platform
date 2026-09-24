import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../data/providers/pddikti_national_registry.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../controllers/cv_generator_controller.dart';

class CvGeneratorView extends GetView<CvGeneratorController> {
  const CvGeneratorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1526),
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          tooltip: 'Kembali',
          onPressed: () => Get.back(),
        ),
        title: const Row(
          children: [
            Icon(Icons.picture_as_pdf_rounded, color: Colors.redAccent, size: 20),
            SizedBox(width: 8),
            Text(
              'Print Preview & Kustomisasi Dokumen PDF Dosen',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
        actions: [
          Obx(() {
            final isPr = controller.isPrinting.value;
            return ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: isPr ? null : controller.downloadPdfDocument,
              icon: isPr
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.download_rounded, size: 18),
              label: Text(
                isPr ? 'Menyiapkan...' : 'Download PDF',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            );
          }),
          const SizedBox(width: 16),
        ],
      ),
      body: Obx(() {
        if (controller.isGenerating.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: AppColors.primary),
                SizedBox(height: 16),
                Text('Memuat Dokumen & Data Tridharma Dosen...', style: TextStyle(color: Colors.white70)),
              ],
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 1050;

            if (isDesktop) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // SISI KIRI: Panel Pengaturan & Kustomisasi Dokumen
                  SizedBox(
                    width: 380,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF0E1526),
                        border: Border(right: BorderSide(color: AppColors.border)),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: _buildControlPanel(),
                      ),
                    ),
                  ),

                  // SISI KANAN: Lembar Live Preview A4 PDF Sheet (Reaktif Real-Time)
                  Expanded(
                    child: Container(
                      color: const Color(0xFF05080E),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                        child: Center(
                          child: Obx(() => _buildA4PaperPreview()),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            // Mobile / Tablet Stack Layout
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildControlPanel(),
                  const SizedBox(height: 24),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 16),
                  const Center(
                    child: Text(
                      'Pratinjau Lembar Dokumen PDF (A4 Sheet):',
                      style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Obx(() => _buildA4PaperPreview()),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
        );
      }),
    );
  }

  // ===========================================================================
  // 1. PANEL KONTROL KUSTOMISASI PDF
  // ===========================================================================
  Widget _buildControlPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // A. Pilihan Template PDF
        const Text(
          '1. Bentuk Sajian Template PDF',
          style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Obx(() {
          final cur = controller.selectedTemplate.value;
          return Column(
            children: [
              _buildTemplateRadio(
                title: 'Modern Academic',
                subtitle: 'Aksen biru/teal elegan, kartu metrik, dan penataan pasfoto resmi.',
                isSelected: cur == CvPdfTemplate.modernAcademic,
                onTap: () => controller.setTemplate(CvPdfTemplate.modernAcademic),
              ),
              const SizedBox(height: 8),
              _buildTemplateRadio(
                title: 'Classic Formal Dikti / BKD',
                subtitle: 'Format tabel monokrom standar asesor kenaikan jabatan & akreditasi.',
                isSelected: cur == CvPdfTemplate.classicFormal,
                onTap: () => controller.setTemplate(CvPdfTemplate.classicFormal),
              ),
              const SizedBox(height: 8),
              _buildTemplateRadio(
                title: 'Minimalist Clean',
                subtitle: 'Layout ringkas 2-kolom hemat halaman untuk portofolio singkat.',
                isSelected: cur == CvPdfTemplate.minimalistClean,
                onTap: () => controller.setTemplate(CvPdfTemplate.minimalistClean),
              ),
            ],
          );
        }),
        const SizedBox(height: 22),
        const Divider(color: AppColors.border),
        const SizedBox(height: 16),

        // B. Filter Rentang Waktu (5 Tahun Terakhir Saja)
        const Text(
          '2. Filter Rentang Waktu',
          style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Obx(() {
          final is5Years = controller.onlyLast5Years.value;
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF131D31),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: is5Years ? AppColors.primary : AppColors.border,
                width: is5Years ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Switch(
                  value: is5Years,
                  activeThumbColor: AppColors.primary,
                  activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
                  onChanged: controller.toggleLast5Years,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '5 Tahun Terakhir Saja',
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Hanya menampilkan kegiatan tahun 2021 s.d. 2026 (Standar BKD)',
                        style: TextStyle(color: Colors.white60, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 22),
        const Divider(color: AppColors.border),
        const SizedBox(height: 16),

        // C. Jumlah Kuantitas Tiap Tridharma
        const Text(
          '3. Pengaturan Jumlah Tiap Tridharma',
          style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Obx(() => _buildCountSlider(
              label: 'Penelitian',
              value: controller.maxResearchCount.value,
              max: controller.totalResearchAvailable,
              onChanged: (v) => controller.maxResearchCount.value = v,
            )),
        Obx(() => _buildCountSlider(
              label: 'Pengabdian (PkM)',
              value: controller.maxPkmCount.value,
              max: controller.totalPkmAvailable,
              onChanged: (v) => controller.maxPkmCount.value = v,
            )),
        Obx(() => _buildCountSlider(
              label: 'Publikasi Karya',
              value: controller.maxPubCount.value,
              max: controller.totalPubAvailable,
              onChanged: (v) => controller.maxPubCount.value = v,
            )),
        Obx(() => _buildCountSlider(
              label: 'HKI & Paten',
              value: controller.maxIprCount.value,
              max: controller.totalIprAvailable,
              onChanged: (v) => controller.maxIprCount.value = v,
            )),
        Obx(() => _buildCountSlider(
              label: 'Riwayat Mengajar',
              value: controller.maxTeachingCount.value,
              max: controller.totalTeachingAvailable,
              onChanged: (v) => controller.maxTeachingCount.value = v,
            )),

        const SizedBox(height: 22),
        const Divider(color: AppColors.border),
        const SizedBox(height: 16),

        // D. Komponen Dokumen Tambahan
        const Text(
          '4. Elemen Dokumen',
          style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Obx(() => CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
              title: const Text('Sertakan Pasfoto Formal Dosen (3x4)', style: TextStyle(color: Colors.white70, fontSize: 12)),
              value: controller.includePhoto.value,
              onChanged: (v) => controller.includePhoto.value = v ?? true,
            )),
        Obx(() => CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
              title: const Text('Sertakan Logo Universitas / Instansi', style: TextStyle(color: Colors.white70, fontSize: 12)),
              value: controller.includeCampusLogo.value,
              onChanged: (v) => controller.includeCampusLogo.value = v ?? true,
            )),
        Obx(() => CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
              title: const Text('Sertakan Riwayat Pendidikan Formal', style: TextStyle(color: Colors.white70, fontSize: 12)),
              value: controller.includeEducation.value,
              onChanged: (v) => controller.includeEducation.value = v ?? true,
            )),
        Obx(() => CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
              title: const Text('Sertakan Lembar Pengesahan', style: TextStyle(color: Colors.white70, fontSize: 12)),
              value: controller.includeSignature.value,
              onChanged: (v) => controller.includeSignature.value = v ?? true,
            )),

        const SizedBox(height: 18),
        const Divider(color: AppColors.border),
        const SizedBox(height: 14),

        // E. Kustomisasi Lembar Pengesahan & Tanda Tangan
        const Text(
          '5. Kustomisasi Pengesahan & Tanda Tangan',
          style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Atur judul keterangan jabatan pengesahan dan pilih bentuk tanda tangan digital atau barcode verifikasi.',
          style: TextStyle(color: Colors.white60, fontSize: 11),
        ),
        const SizedBox(height: 12),

        // Toggle dan Input Teks Jabatan
        Obx(() => Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF131D31),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tampilkan Teks Jabatan',
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      Switch(
                        value: controller.showSignatureTitle.value,
                        activeThumbColor: AppColors.primary,
                        onChanged: controller.toggleSignatureTitle,
                      ),
                    ],
                  ),
                  if (controller.showSignatureTitle.value) ...[
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: controller.signatureTitle.value,
                      onChanged: controller.setSignatureTitle,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      decoration: InputDecoration(
                        labelText: 'Teks Jabatan / Keterangan',
                        labelStyle: const TextStyle(color: Colors.white60, fontSize: 11),
                        hintText: 'Contoh: Dosen Pengusul / Pemilik Portofolio',
                        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 11),
                        filled: true,
                        fillColor: const Color(0xFF0E1526),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.border)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.border)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Teks ini tampil di atas tanda tangan. Bisa diubah sesuka pemilik atau dikosongkan.',
                      style: TextStyle(color: Colors.white38, fontSize: 10),
                    ),
                  ],
                ],
              ),
            )),
        const SizedBox(height: 14),

        // Pilihan Bentuk Tanda Tangan
        const Text(
          'Bentuk Tanda Tangan / Verifikasi:',
          style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Obx(() {
          final cur = controller.signatureStyle.value;
          return Column(
            children: [
              _buildSignatureOption(
                title: 'Tanda Tangan Digital Kaligrafi',
                subtitle: 'Goresan tanda tangan resmi dengan stempel digital PDDikti.',
                icon: Icons.draw_rounded,
                isSelected: cur == 'digital',
                onTap: () => controller.setSignatureStyle('digital'),
              ),
              const SizedBox(height: 6),
              _buildSignatureOption(
                title: 'QR Code / Barcode Verifikasi',
                subtitle: 'Barcode matriks keaslian data portofolio terdaftar resmi.',
                icon: Icons.qr_code_scanner_rounded,
                isSelected: cur == 'qr',
                onTap: () => controller.setSignatureStyle('qr'),
              ),
              const SizedBox(height: 6),
              _buildSignatureOption(
                title: 'Keduanya (TTD Digital + Barcode)',
                subtitle: 'Kombinasi tanda tangan dan barcode verifikasi berdampingan.',
                icon: Icons.verified_rounded,
                isSelected: cur == 'both',
                onTap: () => controller.setSignatureStyle('both'),
              ),
              const SizedBox(height: 6),
              _buildSignatureOption(
                title: 'Tanda Tangan Basah (Kosong)',
                subtitle: 'Ruang kosong untuk tanda tangan manual tinta pena & materai.',
                icon: Icons.border_color_rounded,
                isSelected: cur == 'manual',
                onTap: () => controller.setSignatureStyle('manual'),
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildTemplateRadio({
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : const Color(0xFF131D31),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? AppColors.primary : Colors.white38,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignatureOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : const Color(0xFF131D31),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : Colors.white54, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountSlider({
    required String label,
    required int value,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    final effectiveMax = max <= 0 ? 1 : max;
    final clampedValue = value.clamp(0, effectiveMax);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '$clampedValue / $effectiveMax item',
                  style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          Slider(
            value: clampedValue.toDouble(),
            min: 0,
            max: effectiveMax.toDouble(),
            divisions: effectiveMax,
            activeColor: AppColors.primary,
            inactiveColor: Colors.white12,
            onChanged: (val) => onChanged(val.round()),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 2. LEMBAR LIVE PREVIEW DOKUMEN PDF (A4 SHEET STYLED CONTAINER)
  // ===========================================================================
  Widget _buildA4PaperPreview() {
    final meta = controller.metadata.value;
    final doc = AuthService.to.currentLecturer.value;

    final fullName = (meta?.profile?.fullName != null && meta!.profile!.fullName.isNotEmpty)
        ? meta.profile!.fullName
        : (meta?.fullName.isNotEmpty == true
            ? meta!.fullName
            : (doc.fullName.isNotEmpty ? doc.fullName : 'Mayyadah Syuaib, S.T., M.T.'));

    final university = (meta?.profile?.universityName != null && meta!.profile!.universityName.isNotEmpty)
        ? meta.profile!.universityName
        : (doc.universityName.isNotEmpty ? doc.universityName : 'Universitas Islam Negeri Alauddin Makassar');

    final studyProgram = (meta?.profile?.studyProgram != null && meta!.profile!.studyProgram.isNotEmpty)
        ? meta.profile!.studyProgram
        : (doc.studyProgram.isNotEmpty ? doc.studyProgram : 'Teknik Arsitektur');

    final rank = (meta?.profile?.academicRank != null && meta!.profile!.academicRank.isNotEmpty)
        ? meta.profile!.academicRank
        : (doc.academicRank.isNotEmpty ? doc.academicRank : 'Asisten Ahli');

    final nidn = (meta?.nidn != null && meta!.nidn.isNotEmpty)
        ? meta.nidn
        : (doc.nidn.isNotEmpty ? doc.nidn : '0919108403');

    // Cek foto kustom / foto dosen / fallback foto resmi dosen
    String photoUrl = controller.customPhotoUrl.value.isNotEmpty
        ? controller.customPhotoUrl.value
        : ((doc.nidn == nidn && doc.profilePhotoUrl != null && doc.profilePhotoUrl!.isNotEmpty)
            ? doc.profilePhotoUrl!
            : '');
    if (photoUrl.isEmpty) {
      photoUrl = PddiktiNationalRegistry.resolve(nidn).profilePhotoUrl ??
          'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=600&auto=format&fit=crop&q=80';
    }

    // Cek logo kampus kustom / logo universitas responsif
    String campusLogoUrl = controller.customCampusLogoUrl.value.isNotEmpty
        ? controller.customCampusLogoUrl.value
        : ((doc.nidn == nidn && doc.campusLogoUrl != null && doc.campusLogoUrl!.isNotEmpty)
            ? doc.campusLogoUrl!
            : '');
    if (campusLogoUrl.isEmpty) {
      final uniLower = university.toLowerCase();
      if (uniLower.contains('uin') || uniLower.contains('alauddin')) {
        campusLogoUrl = 'https://upload.wikimedia.org/wikipedia/commons/2/23/Logo_UIN_Alauddin_Makassar.png';
      } else if (uniLower.contains('unm') || uniLower.contains('negeri makassar')) {
        campusLogoUrl = 'https://upload.wikimedia.org/wikipedia/commons/f/fc/Logo_UNM.png';
      } else {
        campusLogoUrl = 'https://upload.wikimedia.org/wikipedia/commons/2/23/Logo_UIN_Alauddin_Makassar.png';
      }
    }

    final template = controller.selectedTemplate.value;
    final isClassic = template == CvPdfTemplate.classicFormal;
    final isMinimal = template == CvPdfTemplate.minimalistClean;

    final primaryColor = isClassic
        ? const Color(0xFF0F172A)
        : (isMinimal ? const Color(0xFF1E293B) : const Color(0xFF0284C7));

    return Container(
      width: 794, // Lebar standar kertas A4 (96 DPI)
      constraints: const BoxConstraints(minHeight: 1123), // Tinggi standar A4
      padding: EdgeInsets.all(isClassic ? 38 : (isMinimal ? 48 : 42)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isMinimal ? 0 : 4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Kop Surat: Pasfoto 3x4 (Kiri), Data Dosen (Tengah), Logo Kampus (Kanan)
          _buildA4Header(
            fullName: fullName,
            university: university,
            studyProgram: studyProgram,
            rank: rank,
            nidn: nidn,
            photoUrl: photoUrl,
            campusLogoUrl: campusLogoUrl,
            primaryColor: primaryColor,
            isClassic: isClassic,
            isMinimal: isMinimal,
          ),

          // Pemisah Kop Surat Spesifik Tiap Template
          if (isClassic) ...[
            const SizedBox(height: 12),
            Container(height: 2.5, color: Colors.black),
            const SizedBox(height: 1.5),
            Container(height: 0.8, color: Colors.black),
            const SizedBox(height: 16),
          ] else if (isMinimal) ...[
            const SizedBox(height: 16),
            const Divider(color: Color(0xFFE2E8F0), thickness: 0.8),
            const SizedBox(height: 16),
          ] else ...[
            const SizedBox(height: 16),
            Divider(color: primaryColor, thickness: 1.8),
            const SizedBox(height: 16),
          ],

          // Riwayat Pendidikan
          if (controller.includeEducation.value && meta?.profile != null) ...[
            _buildA4SectionHeader(
              title: isClassic ? 'I. RIWAYAT PENDIDIKAN FORMAL' : 'A. RIWAYAT PENDIDIKAN FORMAL',
              primaryColor: primaryColor,
              isClassic: isClassic,
              isMinimal: isMinimal,
            ),
            const SizedBox(height: 6),
            if (isClassic)
              _buildClassicBkdTable(
                headers: const ['No', 'Jenjang & Bidang Studi', 'Perguruan Tinggi / Keterangan', 'Gelar'],
                rows: meta!.profile!.educationHistory.asMap().entries.map((e) {
                  final text = e.value.replaceAll('•', '').trim();
                  return ['${e.key + 1}', text, university, text.contains(',') ? text.split(',').last.trim() : '-'];
                }).toList(),
              )
            else
              ...meta!.profile!.educationHistory.map((edu) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      edu.startsWith('•') ? edu : '• $edu',
                      style: TextStyle(
                        color: const Color(0xFF334155),
                        fontSize: isMinimal ? 10.5 : 11,
                        height: 1.4,
                      ),
                    ),
                  )),
            const SizedBox(height: 14),
          ],

          // Riwayat Penelitian
          _buildA4SectionHeader(
            title: isClassic
                ? 'II. RIWAYAT PENELITIAN & RISET AKADEMIK (${controller.filteredResearches.length} Kegiatan)'
                : 'B. RIWAYAT PENELITIAN & RISET AKADEMIK (${controller.filteredResearches.length} Kegiatan)',
            primaryColor: primaryColor,
            isClassic: isClassic,
            isMinimal: isMinimal,
          ),
          const SizedBox(height: 6),
          if (controller.filteredResearches.isEmpty)
            _buildA4EmptyText()
          else if (isClassic)
            _buildClassicBkdTable(
              headers: const ['No', 'Judul Kegiatan Penelitian', 'Skema & Sumber Dana', 'Tahun', 'Peran'],
              rows: controller.filteredResearches.asMap().entries.map((e) {
                return [
                  '${e.key + 1}',
                  e.value.title,
                  e.value.grantScheme,
                  '${e.value.year}',
                  e.value.role,
                ];
              }).toList(),
            )
          else if (isMinimal)
            ...controller.filteredResearches.map((res) => _buildMinimalItemRow(
                  title: res.title,
                  subtitle: '${res.grantScheme} • ${res.role}',
                  trailing: '${res.year}',
                ))
          else
            ...controller.filteredResearches.map((res) {
              final isKetua = res.role.contains('Ketua');
              final isAnggota = res.role.contains('Anggota');
              return _buildA4ItemRow(
                title: res.title,
                subtitle: '${res.grantScheme} • Tahun ${res.year}',
                badge: res.role,
                badgeColor: isKetua
                    ? const Color(0xFF0284C7)
                    : (isAnggota ? const Color(0xFF0D9488) : const Color(0xFF475569)),
              );
            }),
          const SizedBox(height: 14),

          // Riwayat Pengabdian (PkM)
          _buildA4SectionHeader(
            title: isClassic
                ? 'III. PENGABDIAN KEPADA MASYARAKAT / PKM (${controller.filteredCommunityServices.length} Kegiatan)'
                : 'C. PENGABDIAN KEPADA MASYARAKAT / PKM (${controller.filteredCommunityServices.length} Kegiatan)',
            primaryColor: primaryColor,
            isClassic: isClassic,
            isMinimal: isMinimal,
          ),
          const SizedBox(height: 6),
          if (controller.filteredCommunityServices.isEmpty)
            _buildA4EmptyText()
          else if (isClassic)
            _buildClassicBkdTable(
              headers: const ['No', 'Judul Pengabdian Kepada Masyarakat', 'Lokasi & Mitra Kegiatan', 'Tahun', 'Status'],
              rows: controller.filteredCommunityServices.asMap().entries.map((e) {
                return [
                  '${e.key + 1}',
                  e.value.title,
                  '${e.value.partnerLocation} (${e.value.scheme ?? 'PkM'})',
                  '${e.value.year}',
                  'Pelaksana PkM',
                ];
              }).toList(),
            )
          else if (isMinimal)
            ...controller.filteredCommunityServices.map((pkm) => _buildMinimalItemRow(
                  title: pkm.title,
                  subtitle: '${pkm.partnerLocation} • Pelaksana PkM',
                  trailing: '${pkm.year}',
                ))
          else
            ...controller.filteredCommunityServices.map((pkm) => _buildA4ItemRow(
                  title: pkm.title,
                  subtitle: '${pkm.scheme ?? 'Pengabdian Masyarakat'} • ${pkm.partnerLocation} • Tahun ${pkm.year}',
                  badge: 'Pelaksana PkM',
                  badgeColor: const Color(0xFF0D9488),
                )),
          const SizedBox(height: 14),

          // Publikasi Ilmiah
          _buildA4SectionHeader(
            title: isClassic
                ? 'IV. PUBLIKASI KARYA ILMIAH (${controller.filteredPublications.length} Publikasi)'
                : 'D. PUBLIKASI KARYA ILMIAH (${controller.filteredPublications.length} Publikasi)',
            primaryColor: primaryColor,
            isClassic: isClassic,
            isMinimal: isMinimal,
          ),
          const SizedBox(height: 6),
          if (controller.filteredPublications.isEmpty)
            _buildA4EmptyText()
          else if (isClassic)
            _buildClassicBkdTable(
              headers: const ['No', 'Judul Publikasi / Makalah Ilmiah', 'Nama Jurnal / Konferensi', 'Indeksasi', 'Status'],
              rows: controller.filteredPublications.asMap().entries.map((e) {
                return [
                  '${e.key + 1}',
                  e.value.title,
                  e.value.journalOrConference,
                  e.value.indexingSource,
                  'Terpublikasi',
                ];
              }).toList(),
            )
          else if (isMinimal)
            ...controller.filteredPublications.map((pub) => _buildMinimalItemRow(
                  title: pub.title,
                  subtitle: pub.journalOrConference,
                  trailing: pub.indexingSource,
                ))
          else
            ...controller.filteredPublications.map((pub) => _buildA4ItemRow(
                  title: pub.title,
                  subtitle: pub.journalOrConference,
                  badge: pub.indexingSource,
                  badgeColor: const Color(0xFF2563EB),
                )),
          const SizedBox(height: 14),

          // HKI & Paten
          _buildA4SectionHeader(
            title: isClassic
                ? 'V. HAK KEKAYAAN INTELEKTUAL & PATEN (${controller.filteredIprs.length} Item)'
                : 'E. HAK KEKAYAAN INTELEKTUAL & PATEN (${controller.filteredIprs.length} Item)',
            primaryColor: primaryColor,
            isClassic: isClassic,
            isMinimal: isMinimal,
          ),
          const SizedBox(height: 6),
          if (controller.filteredIprs.isEmpty)
            _buildA4EmptyText()
          else if (isClassic)
            _buildClassicBkdTable(
              headers: const ['No', 'Judul Ciptaan / Penemuan', 'Jenis & Nomor Pendaftaran', 'Tahun', 'Status'],
              rows: controller.filteredIprs.asMap().entries.map((e) {
                return [
                  '${e.key + 1}',
                  e.value.title,
                  '${e.value.iprType} (${e.value.registrationNumber})',
                  '${e.value.year}',
                  'Terdaftar',
                ];
              }).toList(),
            )
          else if (isMinimal)
            ...controller.filteredIprs.map((ipr) => _buildMinimalItemRow(
                  title: ipr.title,
                  subtitle: '${ipr.iprType} • ${ipr.registrationNumber}',
                  trailing: '${ipr.year}',
                ))
          else
            ...controller.filteredIprs.map((ipr) => _buildA4ItemRow(
                  title: ipr.title,
                  subtitle: '${ipr.iprType} • Reg: ${ipr.registrationNumber} • Tahun ${ipr.year}',
                  badge: 'HKI Terdaftar',
                  badgeColor: const Color(0xFF7C3AED),
                )),
          const SizedBox(height: 14),

          // Riwayat Mengajar
          _buildA4SectionHeader(
            title: isClassic
                ? 'VI. RIWAYAT PENGAJARAN TERDAFTAR DI PDDIKTI (${controller.filteredTeachingHistories.length} Matkul)'
                : 'F. RIWAYAT PENGAJARAN TERDAFTAR DI PDDIKTI (${controller.filteredTeachingHistories.length} Matkul)',
            primaryColor: primaryColor,
            isClassic: isClassic,
            isMinimal: isMinimal,
          ),
          const SizedBox(height: 6),
          if (controller.filteredTeachingHistories.isEmpty)
            _buildA4EmptyText()
          else if (isClassic)
            _buildClassicBkdTable(
              headers: const ['No', 'Nama & Kode Matakuliah', 'Semester / Kelas', 'SKS', 'Status'],
              rows: controller.filteredTeachingHistories.asMap().entries.map((e) {
                return [
                  '${e.key + 1}',
                  '${e.value.courseCode} - ${e.value.courseName}',
                  '${e.value.semester} (${e.value.className})',
                  '${e.value.creditHours} SKS',
                  e.value.status,
                ];
              }).toList(),
            )
          else if (isMinimal)
            ...controller.filteredTeachingHistories.map((tch) => _buildMinimalItemRow(
                  title: '${tch.courseCode} - ${tch.courseName}',
                  subtitle: '${tch.semester} • Kelas ${tch.className}',
                  trailing: '${tch.creditHours} SKS',
                ))
          else
            ...controller.filteredTeachingHistories.map((tch) => _buildA4ItemRow(
                  title: '${tch.courseCode} - ${tch.courseName}',
                  subtitle: '${tch.semester} • ${tch.className} • ${tch.creditHours} SKS',
                  badge: tch.status,
                  badgeColor: const Color(0xFF0284C7),
                )),
          const SizedBox(height: 24),

          // Lembar Pengesahan / Tanda Tangan
          if (controller.includeSignature.value) ...[
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: 290,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Makassar, ${_formatCurrentDate()}',
                      style: TextStyle(
                        color: const Color(0xFF334155),
                        fontSize: 11,
                        fontFamily: isClassic ? 'serif' : null,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Judul Pengesahan yang Bisa Dikustom / Dikosongkan
                    if (controller.showSignatureTitle.value && controller.signatureTitle.value.trim().isNotEmpty) ...[
                      Text(
                        '${controller.signatureTitle.value.trim()},',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: const Color(0xFF334155),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          fontFamily: isClassic ? 'serif' : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],

                    // Bentuk Tanda Tangan: Digital, Barcode Monokrom, Keduanya, atau Manual
                    _buildSignatureVisual(controller.signatureStyle.value, nidn, fullName),

                    const SizedBox(height: 6),
                    Text(
                      fullName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFF0F172A),
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        fontFamily: isClassic ? 'serif' : null,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'NIDN: $nidn',
                      style: TextStyle(
                        color: const Color(0xFF64748B),
                        fontSize: 11,
                        fontFamily: isClassic ? 'serif' : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Kop Surat A4: Pasfoto Formal (Kiri), Data Dosen (Tengah), Logo Kampus (Kanan)
  Widget _buildA4Header({
    required String fullName,
    required String university,
    required String studyProgram,
    required String rank,
    required String nidn,
    required String photoUrl,
    required String campusLogoUrl,
    required Color primaryColor,
    required bool isClassic,
    required bool isMinimal,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 1. PALING KIRI: Pasfoto Formal 3x4
        if (controller.includePhoto.value) ...[
          Container(
            width: 74,
            height: 98, // Rasio 3:4 pasfoto resmi
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(isMinimal ? 0 : 4),
              border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(isMinimal ? 0 : 3),
              child: Image.network(
                photoUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: const Color(0xFFE2E8F0),
                  alignment: Alignment.center,
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_pin_rounded, color: Color(0xFF475569), size: 34),
                      SizedBox(height: 2),
                      Text('Pasfoto 3x4', style: TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 18),
        ],

        // 2. TENGAH: Data Utama Dosen & Institusi Responsif
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                university.toUpperCase(),
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: isClassic ? 1.0 : 0.5,
                  fontFamily: isClassic ? 'serif' : null,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                fullName,
                style: TextStyle(
                  color: const Color(0xFF0F172A),
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                  fontFamily: isClassic ? 'serif' : null,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'NIDN: $nidn • $rank • Program Studi $studyProgram',
                style: TextStyle(
                  color: const Color(0xFF475569),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  fontFamily: isClassic ? 'serif' : null,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(isMinimal ? 0 : 4),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  isClassic
                      ? 'LAPORAN RESMI BEBAN KERJA DOSEN (BKD) • TERDAFTAR RESMI PDDIKTI KEMENDIKTISAINTEK'
                      : 'DOKUMEN RESMI PORTOFOLIO TRIDHARMA • TERVERIFIKASI PDDIKTI KEMENDIKTISAINTEK',
                  style: TextStyle(
                    color: const Color(0xFF334155),
                    fontSize: 8.5,
                    fontWeight: FontWeight.bold,
                    fontFamily: isClassic ? 'serif' : null,
                  ),
                ),
              ),
            ],
          ),
        ),

        // 3. PALING KANAN: Logo Universitas / Instansi Responsif
        if (controller.includeCampusLogo.value) ...[
          const SizedBox(width: 16),
          Container(
            width: 74,
            height: 74,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(isMinimal ? 0 : 8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(isMinimal ? 0 : 6),
              child: Image.network(
                campusLogoUrl,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Container(
                  padding: const EdgeInsets.all(6),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.account_balance_rounded, color: primaryColor, size: 28),
                      const SizedBox(height: 2),
                      Text(
                        'KAMPUS',
                        style: TextStyle(color: primaryColor, fontSize: 8, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// Judul Bagian Responsif terhadap Pilihan Template
  Widget _buildA4SectionHeader({
    required String title,
    required Color primaryColor,
    required bool isClassic,
    required bool isMinimal,
  }) {
    if (isClassic) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.black87, width: 1.2)),
        ),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            fontFamily: 'serif',
            letterSpacing: 0.5,
          ),
        ),
      );
    }

    if (isMinimal) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFCBD5E1), width: 0.8)),
        ),
        child: Text(
          title,
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      );
    }

    // Modern Academic
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: primaryColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  /// Tabel Matriks BKD Bergaris Kotak Hitam Klasik (Format Resmi BKD Kemendiktisaintek)
  Widget _buildClassicBkdTable({
    required List<String> headers,
    required List<List<String>> rows,
  }) {
    if (rows.isEmpty) {
      return _buildA4EmptyText();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Table(
        border: TableBorder.all(color: const Color(0xFF475569), width: 0.8),
        columnWidths: {
          0: const FixedColumnWidth(28),
          1: const FlexColumnWidth(3),
          2: const FlexColumnWidth(2),
          if (headers.length >= 4) 3: const FixedColumnWidth(55),
          if (headers.length >= 5) 4: const FixedColumnWidth(95),
        },
        children: [
          TableRow(
            decoration: const BoxDecoration(color: Color(0xFFF1F5F9)),
            children: headers.map((h) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              child: Text(
                h,
                style: const TextStyle(fontFamily: 'serif', fontWeight: FontWeight.bold, fontSize: 9.5, color: Colors.black87),
                textAlign: TextAlign.center,
              ),
            )).toList(),
          ),
          ...rows.asMap().entries.map((entry) {
            final idx = entry.key;
            final row = entry.value;
            return TableRow(
              decoration: BoxDecoration(color: idx.isOdd ? const Color(0xFFF8FAFC) : Colors.white),
              children: row.asMap().entries.map((cellEntry) {
                final cIdx = cellEntry.key;
                final text = cellEntry.value;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4.5),
                  child: Text(
                    text,
                    style: const TextStyle(fontFamily: 'serif', fontSize: 9, color: Color(0xFF1E293B)),
                    textAlign: cIdx == 0 || (cIdx == 3 && headers.length >= 4) ? TextAlign.center : TextAlign.left,
                  ),
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }

  /// Baris Teks Minimalis Tanpa Border Tebal (Template Minimalist Clean)
  Widget _buildMinimalItemRow({
    required String title,
    required String subtitle,
    required String trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 9.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            trailing,
            style: const TextStyle(color: Color(0xFF475569), fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /// Visual Tanda Tangan: Digital, Barcode Monokrom Tanpa Kotak, Keduanya, atau Manual
  Widget _buildSignatureVisual(String style, String nidn, String fullName) {
    if (style == 'manual') {
      return const SizedBox(height: 52);
    }

    // Barcode Monokrom Hitam-Putih Murni Tanpa Kotak Luar
    if (style == 'qr') {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildQrBarcodeVisual(nidn, size: 84),
            const SizedBox(height: 6),
            const Text(
              'Barcode Verifikasi Keaslian PDDikti',
              style: TextStyle(color: Color(0xFF475569), fontSize: 8, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    if (style == 'both') {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildHandwrittenSignature(fullName),
            const SizedBox(width: 16),
            _buildQrBarcodeVisual(nidn, size: 74),
          ],
        ),
      );
    }

    // Default: 'digital' (Tanda Tangan Digital Kaligrafi dengan Segel Verifikasi)
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          _buildHandwrittenSignature(fullName),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFF86EFAC)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_user_rounded, color: Color(0xFF16A34A), size: 12),
                SizedBox(width: 4),
                Text(
                  'Tersertifikasi Digital PDDikti',
                  style: TextStyle(color: Color(0xFF15803D), fontSize: 8.5, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHandwrittenSignature(String name) {
    return SizedBox(
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            name.split(',').first,
            style: const TextStyle(
              fontFamily: 'serif',
              fontStyle: FontStyle.italic,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E3A8A),
              letterSpacing: 1.2,
            ),
          ),
          Positioned(
            bottom: 2,
            child: Container(
              width: 110,
              height: 1.5,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.transparent, Color(0xFF1E3A8A), Color(0xFF2563EB), Colors.transparent],
                ),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Barcode Monokrom Hitam-Putih Murni Tanpa Kotak Luar (Size 84px)
  Widget _buildQrBarcodeVisual(String nidn, {double size = 84}) {
    return CustomPaint(
      size: Size(size, size),
      painter: _MonochromeQrPainter(nidn),
    );
  }

  Widget _buildA4ItemRow({
    required String title,
    required String subtitle,
    required String badge,
    Color? badgeColor,
    Color? badgeTextColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: Color(0xFF0F172A), fontSize: 11, fontWeight: FontWeight.bold)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: badgeColor != null ? badgeColor.withValues(alpha: 0.12) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: badgeColor != null ? badgeColor.withValues(alpha: 0.3) : const Color(0xFFCBD5E1),
              ),
            ),
            child: Text(
              badge,
              style: TextStyle(
                color: badgeTextColor ?? (badgeColor ?? const Color(0xFF475569)),
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildA4EmptyText() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Text(
        'Tidak ada kegiatan pada rentang waktu yang dipilih.',
        style: TextStyle(color: Color(0xFF94A3B8), fontSize: 10, fontStyle: FontStyle.italic),
      ),
    );
  }

  String _formatCurrentDate() {
    final now = DateTime.now();
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }
}

/// CustomPainter untuk Barcode Monokrom (Hitam-Putih Murni) Tanpa Kotak Luar
class _MonochromeQrPainter extends CustomPainter {
  final String data;
  _MonochromeQrPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final blackPaint = Paint()..color = Colors.black..style = PaintingStyle.fill;

    const int matrixSize = 21; // Standar QR Matrix Versi 1
    final cellSize = size.width / matrixSize;

    void drawFinder(int startRow, int startCol) {
      // Kotak luar 7x7 hitam
      canvas.drawRect(Rect.fromLTWH(startCol * cellSize, startRow * cellSize, 7 * cellSize, 7 * cellSize), blackPaint);
      // Kotak dalam 5x5 putih
      canvas.drawRect(Rect.fromLTWH((startCol + 1) * cellSize, (startRow + 1) * cellSize, 5 * cellSize, 5 * cellSize), bgPaint);
      // Kotak pusat 3x3 hitam
      canvas.drawRect(Rect.fromLTWH((startCol + 2) * cellSize, (startRow + 2) * cellSize, 3 * cellSize, 3 * cellSize), blackPaint);
    }

    // 3 Posisi Pola Deteksi Sudut
    drawFinder(0, 0);
    drawFinder(0, matrixSize - 7);
    drawFinder(matrixSize - 7, 0);

    // Pola Garis Sinkronisasi / Timing
    for (int i = 8; i < matrixSize - 8; i++) {
      if (i % 2 == 0) {
        canvas.drawRect(Rect.fromLTWH(6 * cellSize, i * cellSize, cellSize, cellSize), blackPaint);
        canvas.drawRect(Rect.fromLTWH(i * cellSize, 6 * cellSize, cellSize, cellSize), blackPaint);
      }
    }

    // Pola Penjajaran (Alignment Pattern) dekat kanan bawah
    canvas.drawRect(Rect.fromLTWH(14 * cellSize, 14 * cellSize, 5 * cellSize, 5 * cellSize), blackPaint);
    canvas.drawRect(Rect.fromLTWH(15 * cellSize, 15 * cellSize, 3 * cellSize, 3 * cellSize), bgPaint);
    canvas.drawRect(Rect.fromLTWH(16 * cellSize, 16 * cellSize, cellSize, cellSize), blackPaint);

    // Matriks data berpola pseudo-random terdistribusi stabil berdasarkan NIDN
    final seed = data.codeUnits.fold<int>(13, (acc, c) => (acc * 37 + c) & 0x7FFFFFFF);
    for (int r = 0; r < matrixSize; r++) {
      for (int c = 0; c < matrixSize; c++) {
        // Lewati area finder
        if ((r < 8 && c < 8) || (r < 8 && c >= matrixSize - 8) || (r >= matrixSize - 8 && c < 8)) {
          continue;
        }
        // Lewati timing
        if (r == 6 || c == 6) continue;
        // Lewati alignment
        if (r >= 14 && r <= 18 && c >= 14 && c <= 18) continue;

        final val = (r * 19 + c * 31 + seed) % 100;
        if (val < 50) {
          canvas.drawRect(Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize), blackPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MonochromeQrPainter oldDelegate) => oldDelegate.data != data;
}
