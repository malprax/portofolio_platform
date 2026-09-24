import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/tri_dharma_model.dart';
import '../../../data/providers/media_storage_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../controllers/portfolio_crud_controller.dart';

class PortfolioCrudView extends GetView<PortfolioCrudController> {
  const PortfolioCrudView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Kelola Portofolio & Tri Dharma Dosen'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Media Assets Upload Section (Foto 3x4, Logo Kampus, Logo Riset/Mitra)
                _buildMediaUploadSection(),
                const SizedBox(height: 28),

                // 2. Form Input Tri Dharma
                _buildTriDharmaFormSection(),
                const SizedBox(height: 32),

                // 3. Daftar Kegiatan Tri Dharma Tersimpan
                _buildActivitiesListSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMediaUploadSection() {
    return Container(
      padding: const EdgeInsets.all(24),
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
              Icon(Icons.add_photo_alternate_outlined, color: AppColors.primary, size: 20),
              SizedBox(width: 10),
              Text('Asset Media & Logo Institusi', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Unggah pasfoto formal 3x4 (untuk CV resmi), logo universitas, dan logo mitra riset/lab.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
          ),
          const Divider(color: AppColors.border, height: 24),

          Obx(() {
            return Row(
              children: [
                // Foto Profil 3x4
                Expanded(
                  child: _buildMediaTile(
                    title: 'Pasfoto Formal (3x4)',
                    subtitle: controller.profilePhotoUrl.value != null ? 'Tersimpan' : 'Belum diunggah',
                    icon: Icons.person_rounded,
                    isUploaded: controller.profilePhotoUrl.value != null,
                    onUpload: () => controller.uploadPhoto(MediaCropRatio.ratio3x4),
                  ),
                ),
                const SizedBox(width: 14),
                // Logo Kampus
                Expanded(
                  child: _buildMediaTile(
                    title: 'Logo Kampus (1:1)',
                    subtitle: controller.campusLogoUrl.value != null ? 'Tersimpan' : 'Belum diunggah',
                    icon: Icons.account_balance_rounded,
                    isUploaded: controller.campusLogoUrl.value != null,
                    onUpload: controller.uploadCampusLogo,
                  ),
                ),
                const SizedBox(width: 14),
                // Logo Mitra / Riset
                Expanded(
                  child: _buildMediaTile(
                    title: 'Logo Mitra / Lab',
                    subtitle: controller.organizerLogoUrl.value != null ? 'Tersimpan' : 'Opsional',
                    icon: Icons.groups_rounded,
                    isUploaded: controller.organizerLogoUrl.value != null,
                    onUpload: controller.uploadOrganizerLogo,
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMediaTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isUploaded,
    required VoidCallback onUpload,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF131D31),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: isUploaded ? Colors.greenAccent.withValues(alpha: 0.5) : AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: isUploaded ? Colors.greenAccent : Colors.white60, size: 28),
          const SizedBox(height: 8),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          Text(subtitle, style: TextStyle(color: isUploaded ? Colors.greenAccent : Colors.white54, fontSize: 10)),
          const SizedBox(height: 10),
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            onPressed: onUpload,
            child: Text(isUploaded ? 'Ganti' : 'Unggah', style: const TextStyle(color: AppColors.primary, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildTriDharmaFormSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1526),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Tambah Kegiatan Tri Dharma', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // Category Selector
          Obx(() {
            return Row(
              children: DharmaCategory.values.map((cat) {
                final isSelected = controller.selectedCategory.value == cat;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ChoiceChip(
                      label: Text(cat.name.capitalizeFirst ?? cat.name),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      onSelected: (_) => controller.selectedCategory.value = cat,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: 16),

          TextField(
            controller: controller.titleController,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: const InputDecoration(
              labelText: 'Judul Kegiatan / Publikasi / Pengabdian',
              filled: true,
              fillColor: Color(0xFF131D31),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: controller.organizerController,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'Penyelenggara / Penerbit / Jurnal (LPDP, BRIN, IEEE, dll)',
                    filled: true,
                    fillColor: Color(0xFF131D31),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller.yearController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'Tahun',
                    filled: true,
                    fillColor: Color(0xFF131D31),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
            ),
            onPressed: controller.addActivity,
            icon: const Icon(Icons.add_rounded, color: Colors.white),
            label: const Text('Simpan ke Daftar Portofolio', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitiesListSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Daftar Rekam Tri Dharma Tersimpan', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          if (controller.activities.isEmpty) {
            return const Center(
              child: Text('Belum ada kegiatan Tri Dharma yang ditambahkan.', style: TextStyle(color: Colors.white54)),
            );
          }

          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.activities.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final act = controller.activities[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E1526),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(act.category.name.toUpperCase(), style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(act.title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                          Text('${act.organizer ?? 'Mandiri'} • ${act.year}', style: const TextStyle(color: Colors.white60, fontSize: 11)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                      onPressed: () => controller.removeActivity(act.id),
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ],
    );
  }
}
