import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/academic_metadata_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../controllers/pddikti_sync_controller.dart';

class PddiktiSyncView extends GetView<PddiktiSyncController> {
  const PddiktiSyncView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white70),
          onPressed: () => Get.back(),
        ),
        title: const Text('Integrasi REST API PDDikti & SINTA'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Info Banner
                _buildInfoBanner(),
                const SizedBox(height: 20),

                // Form Input NIDN & SINTA ID
                _buildInputForm(),
                const SizedBox(height: 24),

                // Dynamic Status Banner & Validation Notice
                Obx(() {
                  if (controller.syncStatus.value.isEmpty) return const SizedBox.shrink();
                  final isSuccess = controller.metadata.value != null;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSuccess ? Colors.green.withValues(alpha: 0.12) : Colors.amber.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: isSuccess ? Colors.greenAccent.withValues(alpha: 0.4) : Colors.amberAccent.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isSuccess ? Icons.verified_user_rounded : Icons.info_outline_rounded,
                              color: isSuccess ? Colors.greenAccent : Colors.amberAccent,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                controller.syncStatus.value,
                                style: TextStyle(
                                  color: isSuccess ? Colors.greenAccent : Colors.amberAccent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (controller.validationNotice.value.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.only(left: 32),
                            child: Text(
                              controller.validationNotice.value,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),

                // 4-Category Data Display
                Obx(() {
                  final meta = controller.metadata.value;
                  if (meta == null && controller.isLoading.value) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (meta == null) {
                    return _buildEmptyState();
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Overview Counter Bar
                      _buildOverviewCounters(meta),
                      const SizedBox(height: 20),

                      // Category Tabs
                      _buildCategoryTabs(meta),
                      const SizedBox(height: 16),

                      // Category Content List
                      _buildTabContent(meta),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1526),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(Icons.cloud_sync_rounded, color: AppColors.primary, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sinkronisasi Otomatis 4 Kategori Metadata Tri Dharma',
                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tarik metadata resmi Penelitian, Pengabdian (PkM), Publikasi Terindeks, dan HKI/Paten langsung dari REST API PDDikti & SINTA Kemdikbudristek.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputForm() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1526),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 500;
              if (isWide) {
                return Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        label: 'Nomor Induk Dosen Nasional (NIDN)',
                        controller: controller.nidnController,
                        hint: '0012089401',
                        icon: Icons.badge_outlined,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        label: 'SINTA Author ID',
                        controller: controller.sintaIdController,
                        hint: '6718294',
                        icon: Icons.school_outlined,
                      ),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  _buildTextField(
                    label: 'Nomor Induk Dosen Nasional (NIDN)',
                    controller: controller.nidnController,
                    hint: '0012089401',
                    icon: Icons.badge_outlined,
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    label: 'SINTA Author ID',
                    controller: controller.sintaIdController,
                    hint: '6718294',
                    icon: Icons.school_outlined,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Obx(() {
            return Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                    ),
                    onPressed: controller.isLoading.value ? null : controller.syncFromPddikti,
                    icon: controller.isLoading.value
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.cloud_download_rounded, color: Colors.white),
                    label: const Text(
                      'Tarik Metadata PDDikti & SINTA',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                  ),
                  onPressed: controller.uploadManualFallback,
                  child: const Text('Fallback Manual', style: TextStyle(color: Colors.white70, fontSize: 13)),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
            filled: true,
            fillColor: const Color(0xFF131D31),
            prefixIcon: Icon(icon, color: Colors.white54, size: 20),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: BorderSide(color: AppColors.border),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewCounters(AcademicMetadataModel meta) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1526),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildCounterItem('Penelitian', meta.researches.length.toString(), Colors.blueAccent),
          _buildCounterItem('Pengabdian (PkM)', meta.communityServices.length.toString(), Colors.tealAccent),
          _buildCounterItem('Publikasi Ilmiah', meta.publications.length.toString(), Colors.purpleAccent),
          _buildCounterItem('Total Sitasi', meta.totalCitations.toString(), Colors.amberAccent),
          _buildCounterItem('HKI / Paten', meta.iprs.length.toString(), Colors.greenAccent),
        ],
      ),
    );
  }

  Widget _buildCounterItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ],
    );
  }

  Widget _buildCategoryTabs(AcademicMetadataModel meta) {
    return Obx(() {
      final selected = controller.selectedTab.value;
      return Row(
        children: [
          _buildTabButton(0, 'Penelitian (${meta.researches.length})', Icons.science_outlined, selected == 0),
          const SizedBox(width: 8),
          _buildTabButton(1, 'Pengabdian (${meta.communityServices.length})', Icons.volunteer_activism_outlined, selected == 1),
          const SizedBox(width: 8),
          _buildTabButton(2, 'Publikasi (${meta.publications.length})', Icons.menu_book_outlined, selected == 2),
          const SizedBox(width: 8),
          _buildTabButton(3, 'HKI & Paten (${meta.iprs.length})', Icons.verified_outlined, selected == 3),
        ],
      );
    });
  }

  Widget _buildTabButton(int index, String label, IconData icon, bool isActive) {
    return Expanded(
      child: InkWell(
        onTap: () => controller.setTab(index),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary.withValues(alpha: 0.15) : const Color(0xFF0E1526),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: isActive ? AppColors.primary : AppColors.border,
              width: isActive ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: isActive ? AppColors.primary : Colors.white60, size: 18),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.white70,
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(AcademicMetadataModel meta) {
    return Obx(() {
      switch (controller.selectedTab.value) {
        case 0:
          return _buildPenelitianList(meta.researches);
        case 1:
          return _buildPengabdianList(meta.communityServices);
        case 2:
          return _buildPublikasiList(meta.publications);
        case 3:
          return _buildIprList(meta.iprs);
        default:
          return const SizedBox.shrink();
      }
    });
  }

  // 1. Tab Penelitian
  Widget _buildPenelitianList(List<ResearchMetadata> list) {
    if (list.isEmpty) return _buildEmptyCategory('Belum ada data penelitian terverifikasi.');
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final item = list[i];
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1526),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.blueAccent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.4)),
                    ),
                    child: Text(item.role, style: const TextStyle(color: Colors.blueAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('${item.year}', style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                  const Spacer(),
                  if (item.fundingAmount != null)
                    Text(
                      'Rp ${(item.fundingAmount! / 1000000).toStringAsFixed(0)} Juta',
                      style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(item.title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, height: 1.3)),
              const SizedBox(height: 6),
              Text('Skema: ${item.grantScheme}', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
            ],
          ),
        );
      },
    );
  }

  // 2. Tab Pengabdian (PkM)
  Widget _buildPengabdianList(List<CommunityServiceMetadata> list) {
    if (list.isEmpty) return _buildEmptyCategory('Belum ada data pengabdian (PkM) terverifikasi.');
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final item = list[i];
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1526),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.tealAccent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.4)),
                    ),
                    child: const Text('Pengabdian (PkM)', style: TextStyle(color: Colors.tealAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  Text('${item.year}', style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 10),
              Text(item.title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, height: 1.3)),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, color: Colors.white38, size: 14),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text('Lokasi/Mitra: ${item.partnerLocation}', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // 3. Tab Publikasi Ilmiah
  Widget _buildPublikasiList(List<PublicationMetadata> list) {
    if (list.isEmpty) return _buildEmptyCategory('Belum ada data publikasi terverifikasi.');
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final item = list[i];
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1526),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.purpleAccent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.4)),
                    ),
                    child: Text(item.indexingSource, style: const TextStyle(color: Colors.purpleAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.format_quote_rounded, color: Colors.amberAccent, size: 14),
                        const SizedBox(width: 3),
                        Text('${item.citationCount} Sitasi', style: const TextStyle(color: Colors.amberAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(item.title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, height: 1.3)),
              const SizedBox(height: 6),
              Text(item.journalOrConference, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12, fontStyle: FontStyle.italic)),
              if (item.doi != null) ...[
                const SizedBox(height: 4),
                Text('DOI: https://doi.org/${item.doi}', style: const TextStyle(color: AppColors.primary, fontSize: 11)),
              ],
            ],
          ),
        );
      },
    );
  }

  // 4. Tab HKI & Paten
  Widget _buildIprList(List<IprMetadata> list) {
    if (list.isEmpty) return _buildEmptyCategory('Belum ada data HKI atau Paten terverifikasi.');
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final item = list[i];
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1526),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.greenAccent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.4)),
                    ),
                    child: Text(item.iprType, style: const TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  Text('${item.year}', style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 10),
              Text(item.title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, height: 1.3)),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.verified_user_outlined, color: Colors.white38, size: 14),
                  const SizedBox(width: 4),
                  Text('No. Pendaftaran/Sertifikat: ${item.registrationNumber}', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyCategory(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36),
      alignment: Alignment.center,
      child: Text(message, style: const TextStyle(color: Colors.white38, fontSize: 13)),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1526),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.folder_open_rounded, color: Colors.white38, size: 48),
          const SizedBox(height: 12),
          const Text('Belum Ada Metadata Dimuat', style: TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(
            'Masukkan NIDN dan SINTA ID lalu klik tombol "Tarik Metadata PDDikti & SINTA" untuk mengambil data resmi.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
