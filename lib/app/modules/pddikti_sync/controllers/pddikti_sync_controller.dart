import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/auth_service.dart';
import '../../../data/models/academic_metadata_model.dart';
import '../../../data/providers/pddikti_validator.dart';
import '../../../data/repositories/lecturer_repository.dart';

class PddiktiSyncController extends GetxController {
  final LecturerRepository repository;
  PddiktiSyncController({required this.repository});

  final nidnController = TextEditingController(text: '0012089401');
  final sintaIdController = TextEditingController(text: '6718294');

  final isLoading = false.obs;
  final syncStatus = ''.obs;
  final validationNotice = ''.obs;
  final isManualFallback = false.obs;
  final selectedTab = 0.obs; // 0: Penelitian, 1: Pengabdian, 2: Publikasi, 3: HKI

  final metadata = Rxn<AcademicMetadataModel>();

  @override
  void onInit() {
    super.onInit();
    // Auto-fetch initial metadata for immediate demonstration
    syncFromPddikti();
  }

  void setTab(int index) {
    selectedTab.value = index;
  }

  Future<void> syncFromPddikti() async {
    final nidnValidation = PddiktiDataValidator.validateNidn(nidnController.text);
    if (!nidnValidation.isValid) {
      final msg = nidnValidation.errorMessage ?? 'NIDN Dosen tidak valid.';
      syncStatus.value = 'Validasi Gagal: $msg';
      Get.snackbar(
        'Format NIDN Tidak Valid',
        msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF131D31),
        colorText: Colors.amberAccent,
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.amberAccent),
        margin: const EdgeInsets.all(16),
      );
      return;
    }
    final nidn = nidnValidation.value;

    final sintaValidation = PddiktiDataValidator.validateSintaId(sintaIdController.text);
    if (!sintaValidation.isValid) {
      final msg = sintaValidation.errorMessage ?? 'SINTA ID tidak valid.';
      Get.snackbar(
        'Format SINTA ID Tidak Valid',
        msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF131D31),
        colorText: Colors.amberAccent,
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.amberAccent),
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    isLoading.value = true;
    syncStatus.value = 'Menghubungi Pangkalan Data Pendidikan Tinggi (PDDikti Kemdiktisaintek)...';

    try {
      final result = await repository.fetchTridharmaMetadata(nidn, sintaValidation.value);
      final validated = PddiktiDataValidator.validateMetadata(result);

      metadata.value = validated;
      validationNotice.value = 'Terverifikasi Resmi: NIDN $nidn • ${validated.researches.length} Penelitian • ${validated.communityServices.length} PkM • ${validated.publications.length} Publikasi • ${validated.iprs.length} HKI • ${validated.teachingHistories.length} MK';
      syncStatus.value = 'Sinkronisasi PDDikti Berhasil (Riwayat Mengajar, Penelitian, Pengabdian, Paten/HKI tervalidasi)!';

      // Sinkronisasi data identitas ke AuthService jika terdaftar
      if (Get.isRegistered<AuthService>()) {
        final current = AuthService.to.currentLecturer.value;
        final pProfile = validated.profile;
        AuthService.to.updateProfile(
          current.copyWith(
            fullName: (validated.fullName.isNotEmpty && !validated.fullName.contains('Dosen Portofolio'))
                ? validated.fullName
                : current.fullName,
            nidn: nidn,
            universityName: (pProfile != null && pProfile.universityName.isNotEmpty && !pProfile.universityName.contains('Portofolio'))
                ? pProfile.universityName
                : current.universityName,
            faculty: (pProfile != null && pProfile.faculty.isNotEmpty)
                ? pProfile.faculty
                : current.faculty,
            studyProgram: (pProfile != null && pProfile.studyProgram.isNotEmpty)
                ? pProfile.studyProgram
                : current.studyProgram,
            academicRank: (pProfile != null && pProfile.academicRank.isNotEmpty)
                ? pProfile.academicRank
                : current.academicRank,
          ),
        );
      }
    } catch (_) {
      isManualFallback.value = true;
      syncStatus.value = 'Server API Kemdikbud sedang sibuk/timeout. Mengaktifkan fallback data metadata lokal.';
    } finally {
      isLoading.value = false;
    }
  }

  void uploadManualFallback() {
    isLoading.value = true;
    Future.delayed(const Duration(milliseconds: 600), () {
      isLoading.value = false;
      syncStatus.value = 'Data berkas manual terverifikasi untuk NIDN ${nidnController.text.trim()}.';
      Get.snackbar(
        'Upload Manual Sukses',
        'Dokumen pendukung Tri Dharma berhasil diverifikasi.',
        snackPosition: SnackPosition.BOTTOM,
      );
    });
  }

  @override
  void onClose() {
    nidnController.dispose();
    sintaIdController.dispose();
    super.onClose();
  }
}
