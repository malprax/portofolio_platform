import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/auth_service.dart';
import '../../../data/providers/pddikti_national_registry.dart';
import '../../../data/providers/pddikti_validator.dart';
import '../../../data/repositories/lecturer_repository.dart';
import '../../../routes/app_routes.dart';
import '../../home/controllers/home_controller.dart';

class ProfileController extends GetxController {
  final LecturerRepository? _lecturerRepository;

  ProfileController({LecturerRepository? lecturerRepository})
      : _lecturerRepository = lecturerRepository;

  final fullNameController = TextEditingController();
  final nidnController = TextEditingController();
  final emailController = TextEditingController();
  final universityController = TextEditingController();
  final facultyController = TextEditingController();
  final studyProgramController = TextEditingController();
  final academicRankController = TextEditingController();
  final bioController = TextEditingController();
  final photoUrlController = TextEditingController(); // Pasfoto Formal 3:4 (Portofolio & PDF BKD)
  final websitePhotoUrlController = TextEditingController(); // Foto Profil Website Full Badan / Potret HD
  final campusLogoUrlController = TextEditingController(); // Logo Universitas / Instansi

  final selectedTemplate = 'cyber_dark'.obs;
  final isSaving = false.obs;
  final isSyncingPddikti = false.obs;
  final isUploadingPhoto = false.obs;
  final isUploadingWebsitePhoto = false.obs;
  final lastSyncedTime = Rxn<DateTime>();

  @override
  void onInit() {
    super.onInit();
    loadCurrentProfile();
  }

  void loadCurrentProfile() {
    final doc = AuthService.to.currentLecturer.value;
    // Semua form berawal kosong jika belum disinkronkan dari NIDN
    fullNameController.text = doc.fullName;
    nidnController.text = doc.nidn;
    emailController.text = doc.email;
    universityController.text = doc.universityName;
    facultyController.text = doc.faculty;
    studyProgramController.text = doc.studyProgram;
    academicRankController.text = doc.academicRank;
    bioController.text = doc.bio ?? '';
    photoUrlController.text = doc.profilePhotoUrl ?? '';
    websitePhotoUrlController.text = doc.websitePhotoUrl ?? '';
    campusLogoUrlController.text = doc.campusLogoUrl ?? '';
    selectedTemplate.value = doc.selectedTemplate;
  }

  void clearForm() {
    fullNameController.clear();
    nidnController.clear();
    emailController.clear();
    universityController.clear();
    facultyController.clear();
    studyProgramController.clear();
    academicRankController.clear();
    bioController.clear();
    photoUrlController.clear();
    websitePhotoUrlController.clear();
    campusLogoUrlController.clear();
    AuthService.to.updateProfile(AuthService.defaultOwner);
  }

  /// Upload Pasfoto Formal 3:4 (Portofolio & PDF BKD)
  Future<void> simulateUploadPhoto() async {
    isUploadingPhoto.value = true;
    await Future.delayed(const Duration(milliseconds: 600));
    const samplePhoto = 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=600&auto=format&fit=crop&q=80';
    photoUrlController.text = samplePhoto;
    isUploadingPhoto.value = false;
    if (_canShowSnackbar) {
      Get.snackbar(
        'Pasfoto Formal 3x4 Berhasil Diunggah',
        'Pasfoto resmi dokumen telah disematkan (Rekomendasi 472x629 px, Maks. 2 MB).',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  /// Upload Foto Profil Website Full Badan / Potret HD
  Future<void> simulateUploadWebsitePhoto() async {
    isUploadingWebsitePhoto.value = true;
    await Future.delayed(const Duration(milliseconds: 600));
    const samplePhoto = 'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=1080&auto=format&fit=crop&q=80';
    websitePhotoUrlController.text = samplePhoto;
    isUploadingWebsitePhoto.value = false;
    if (_canShowSnackbar) {
      Get.snackbar(
        'Foto Profil Website Berhasil Diunggah',
        'Foto profil website full badan telah disematkan (Rekomendasi 1080x1350 px, Maks. 5 MB).',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.teal.withValues(alpha: 0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  Future<void> syncAndSaveProfile() async {
    final rawNidn = nidnController.text.trim();
    if (rawNidn.isEmpty) {
      if (_canShowSnackbar) {
        Get.snackbar(
          'NIDN Diperlukan',
          'Silakan masukkan NIDN dosen (bisa NIDN apa saja untuk uji coba).',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.amber.shade900,
          colorText: Colors.white,
          icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
          margin: const EdgeInsets.all(16),
        );
      }
      return;
    }

    final nidnRes = PddiktiDataValidator.validateNidn(rawNidn);
    final nidn = nidnRes.value.isNotEmpty ? nidnRes.value : rawNidn;

    isSyncingPddikti.value = true;
    try {
      final repo = _lecturerRepository ??
          (Get.isRegistered<LecturerRepository>()
              ? Get.find<LecturerRepository>()
              : null);

      if (repo != null) {
        final lecturer = await repo.getProfileByNidn(nidn);
        final isLive = lecturer?.isLiveSync == true;
        final meta = await repo.fetchTridharmaMetadata(nidn, '');

        // Cek apakah NIDN berganti dari profil sebelumnya di AuthService
        final isDifferentNidn = Get.isRegistered<AuthService>() &&
            AuthService.to.currentLecturer.value.nidn.isNotEmpty &&
            AuthService.to.currentLecturer.value.nidn != nidn;

        final userTypedName = fullNameController.text.trim();
        final userTypedUniv = universityController.text.trim();
        final userTypedFaculty = facultyController.text.trim();
        final userTypedProdi = studyProgramController.text.trim();
        final userTypedRank = academicRankController.text.trim();
        final userTypedBio = bioController.text.trim();
        final userTypedEmail = emailController.text.trim();

        final hasRealTypedName = userTypedName.isNotEmpty &&
            !userTypedName.contains('Dosen Portofolio') &&
            !userTypedName.contains('Dosen Terdaftar');

        final isKnownLecturer = lecturer != null &&
            !lecturer.fullName.contains('Dosen Terdaftar') &&
            !lecturer.fullName.contains('Dosen Portofolio');

        String candidateFullName;
        if (isLive && lecturer != null) {
          candidateFullName = lecturer.fullName;
        } else if (isDifferentNidn && isKnownLecturer) {
          candidateFullName = lecturer.fullName;
        } else if (hasRealTypedName) {
          candidateFullName = userTypedName;
        } else {
          candidateFullName = (lecturer?.fullName.isNotEmpty == true)
              ? lecturer!.fullName
              : (meta.fullName.isNotEmpty ? meta.fullName : 'Dosen Terdaftar');
        }

        final fullName = PddiktiDataValidator.validateFullName(candidateFullName);

        String candidateUniv;
        if (isLive && lecturer != null) {
          candidateUniv = lecturer.universityName;
        } else if (isDifferentNidn && isKnownLecturer) {
          candidateUniv = lecturer.universityName;
        } else if (userTypedUniv.isNotEmpty && !userTypedUniv.toLowerCase().contains('portofolio')) {
          candidateUniv = userTypedUniv;
        } else {
          candidateUniv = (lecturer?.universityName.isNotEmpty == true)
              ? lecturer!.universityName
              : (meta.profile?.universityName ?? 'Universitas Terdaftar');
        }

        final university = PddiktiDataValidator.validateUniversity(candidateUniv);

        String candidateFaculty;
        if (isLive || (isDifferentNidn && isKnownLecturer)) {
          candidateFaculty = lecturer?.faculty.isNotEmpty == true ? lecturer!.faculty : (meta.profile?.faculty ?? 'Fakultas Teknik');
        } else if (userTypedFaculty.isNotEmpty) {
          candidateFaculty = userTypedFaculty;
        } else {
          candidateFaculty = lecturer?.faculty.isNotEmpty == true ? lecturer!.faculty : (meta.profile?.faculty ?? 'Fakultas Teknik');
        }
        final faculty = candidateFaculty;

        String candidateProdi;
        if (isLive || (isDifferentNidn && isKnownLecturer)) {
          candidateProdi = lecturer?.studyProgram.isNotEmpty == true ? lecturer!.studyProgram : (meta.profile?.studyProgram ?? 'Program Studi');
        } else if (userTypedProdi.isNotEmpty) {
          candidateProdi = userTypedProdi;
        } else {
          candidateProdi = lecturer?.studyProgram.isNotEmpty == true ? lecturer!.studyProgram : (meta.profile?.studyProgram ?? 'Program Studi');
        }
        final studyProgram = PddiktiDataValidator.validateStudyProgram(candidateProdi);

        String candidateRank;
        if (isLive || (isDifferentNidn && isKnownLecturer)) {
          candidateRank = lecturer?.academicRank.isNotEmpty == true ? lecturer!.academicRank : (meta.profile?.academicRank ?? 'Lektor');
        } else if (userTypedRank.isNotEmpty) {
          candidateRank = userTypedRank;
        } else {
          candidateRank = lecturer?.academicRank.isNotEmpty == true ? lecturer!.academicRank : (meta.profile?.academicRank ?? 'Lektor');
        }
        final academicRank = PddiktiDataValidator.validateAcademicRank(candidateRank);

        final email = userTypedEmail.isNotEmpty && !isDifferentNidn
            ? userTypedEmail
            : (lecturer?.email.isNotEmpty == true
                ? lecturer!.email
                : (emailController.text.trim().isNotEmpty ? emailController.text.trim() : 'dosen.$nidn@kemdikbud.go.id'));

        final bio = userTypedBio.isNotEmpty && !isDifferentNidn
            ? userTypedBio
            : ((studyProgram.isNotEmpty && university.isNotEmpty)
                ? 'Dosen ${academicRank.isNotEmpty ? academicRank : 'Pengajar'} pada Program Studi / Bidang Ilmu $studyProgram, $university. Kualifikasi akademik terdaftar aktif di Pangkalan Data Pendidikan Tinggi (PDDikti).'
                : (lecturer?.bio ?? 'Dosen terdaftar aktif di Pangkalan Data Pendidikan Tinggi (PDDikti).'));

        // Kotak-kotak terisi otomatis dari data sinkronisasi
        fullNameController.text = fullName;
        academicRankController.text = academicRank;
        universityController.text = university;
        facultyController.text = faculty;
        studyProgramController.text = studyProgram;
        emailController.text = email;
        bioController.text = bio;
        lastSyncedTime.value = DateTime.now();

        if (photoUrlController.text.trim().isEmpty && lecturer?.profilePhotoUrl != null) {
          photoUrlController.text = lecturer!.profilePhotoUrl!;
        }
        if (websitePhotoUrlController.text.trim().isEmpty && lecturer?.websitePhotoUrl != null) {
          websitePhotoUrlController.text = lecturer!.websitePhotoUrl!;
        }
        if (campusLogoUrlController.text.trim().isEmpty && lecturer?.campusLogoUrl != null) {
          campusLogoUrlController.text = lecturer!.campusLogoUrl!;
        }

        // Simpan langsung ke AuthService
        final current = AuthService.to.currentLecturer.value;
        final updated = current.copyWith(
          fullName: fullName,
          nidn: nidn,
          universityName: university,
          faculty: faculty,
          studyProgram: studyProgram,
          academicRank: academicRank,
          email: email,
          bio: bio,
          profilePhotoUrl: photoUrlController.text.trim().isNotEmpty ? photoUrlController.text.trim() : current.profilePhotoUrl,
          websitePhotoUrl: websitePhotoUrlController.text.trim().isNotEmpty ? websitePhotoUrlController.text.trim() : current.websitePhotoUrl,
          campusLogoUrl: campusLogoUrlController.text.trim().isNotEmpty ? campusLogoUrlController.text.trim() : current.campusLogoUrl,
          selectedTemplate: selectedTemplate.value,
        );
        AuthService.to.updateProfile(updated);

        // Jika HomeController aktif, sinkronkan data beranda
        if (Get.isRegistered<HomeController>()) {
          Get.find<HomeController>().loadPddiktiData();
        }

        if (_canShowSnackbar) {
          Get.snackbar(
            'Data Berhasil Disinkronkan & Disimpan',
            isLive
                ? 'Seluruh data resmi NIDN $nidn telah ditarik langsung dari PDDikti live.'
                : 'Data NIDN uji coba ($nidn) berhasil diaktifkan dan disimpan ke profil.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.withValues(alpha: 0.9),
            colorText: Colors.white,
            icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 4),
          );
        }
      }
    } catch (e) {
      debugPrint('ℹ️ [Profile Sync Fallback] $e');
      final fallbackRecord = PddiktiNationalRegistry.resolve(
        nidn,
        customName: fullNameController.text.trim().isNotEmpty ? fullNameController.text.trim() : null,
        customUniversity: universityController.text.trim().isNotEmpty ? universityController.text.trim() : null,
        customStudyProgram: studyProgramController.text.trim().isNotEmpty ? studyProgramController.text.trim() : null,
      );

      final hasRealTypedName = fullNameController.text.trim().isNotEmpty &&
          !fullNameController.text.trim().contains('Dosen Portofolio') &&
          !fullNameController.text.trim().contains('Dosen Terdaftar');
      final fullName = hasRealTypedName ? fullNameController.text.trim() : fallbackRecord.fullName;
      final university = universityController.text.trim().isNotEmpty ? universityController.text.trim() : fallbackRecord.universityName;
      final faculty = facultyController.text.trim().isNotEmpty ? facultyController.text.trim() : fallbackRecord.faculty;
      final studyProgram = studyProgramController.text.trim().isNotEmpty ? studyProgramController.text.trim() : fallbackRecord.studyProgram;
      final academicRank = academicRankController.text.trim().isNotEmpty ? academicRankController.text.trim() : fallbackRecord.academicRank;
      final email = emailController.text.trim().isNotEmpty ? emailController.text.trim() : fallbackRecord.email;
      final bio = bioController.text.trim().isNotEmpty ? bioController.text.trim() : fallbackRecord.bio;

      fullNameController.text = fullName;
      universityController.text = university;
      facultyController.text = faculty;
      studyProgramController.text = studyProgram;
      academicRankController.text = academicRank;
      emailController.text = email;
      bioController.text = bio;

      final current = AuthService.to.currentLecturer.value;
      final updated = current.copyWith(
        fullName: fullName,
        nidn: nidn,
        universityName: university,
        faculty: faculty,
        studyProgram: studyProgram,
        academicRank: academicRank,
        email: email,
        bio: bio,
        profilePhotoUrl: photoUrlController.text.trim().isNotEmpty ? photoUrlController.text.trim() : current.profilePhotoUrl,
        websitePhotoUrl: websitePhotoUrlController.text.trim().isNotEmpty ? websitePhotoUrlController.text.trim() : current.websitePhotoUrl,
        campusLogoUrl: campusLogoUrlController.text.trim().isNotEmpty ? campusLogoUrlController.text.trim() : current.campusLogoUrl,
        selectedTemplate: selectedTemplate.value,
      );
      AuthService.to.updateProfile(updated);

      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().loadPddiktiData();
      }

      if (_canShowSnackbar) {
        Get.snackbar(
          'Profil Uji Coba Tersimpan',
          'NIDN $nidn berhasil diaktifkan dengan data uji coba.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.teal.withValues(alpha: 0.9),
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 4),
        );
      }
    } finally {
      isSyncingPddikti.value = false;
    }
  }

  Future<void> syncFromPddikti() => syncAndSaveProfile();

  bool get _canShowSnackbar {
    try {
      return WidgetsBinding.instance.lifecycleState != null && Get.key.currentState != null;
    } catch (_) {
      return false;
    }
  }

  void selectTemplate(String templateKey) {
    selectedTemplate.value = templateKey;
  }

  void saveProfile() {
    isSaving.value = true;
    final current = AuthService.to.currentLecturer.value;

    final updated = current.copyWith(
      fullName: fullNameController.text.trim().isNotEmpty ? fullNameController.text.trim() : current.fullName,
      nidn: nidnController.text.trim().isNotEmpty ? nidnController.text.trim() : current.nidn,
      email: emailController.text.trim(),
      universityName: universityController.text.trim(),
      faculty: facultyController.text.trim(),
      studyProgram: studyProgramController.text.trim(),
      academicRank: academicRankController.text.trim(),
      bio: bioController.text.trim(),
      profilePhotoUrl: photoUrlController.text.trim().isNotEmpty ? photoUrlController.text.trim() : null,
      websitePhotoUrl: websitePhotoUrlController.text.trim().isNotEmpty ? websitePhotoUrlController.text.trim() : null,
      campusLogoUrl: campusLogoUrlController.text.trim().isNotEmpty ? campusLogoUrlController.text.trim() : null,
      selectedTemplate: selectedTemplate.value,
    );

    AuthService.to.updateProfile(updated);

    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().loadPddiktiData();
    }

    isSaving.value = false;

    if (_canShowSnackbar) {
      Get.snackbar(
        'Profil Berhasil Diperbarui',
        'Data portofolio dan NIDN ${updated.nidn} telah tersimpan dan aktif.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.9),
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
        margin: const EdgeInsets.all(16),
      );
    }
  }

  void logout() {
    AuthService.to.logout();
    Get.offAllNamed(AppRoutes.home);
    Get.snackbar(
      'Berhasil Keluar',
      'Sesi login Anda telah diakhiri.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blueGrey.withValues(alpha: 0.9),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  void onClose() {
    fullNameController.dispose();
    nidnController.dispose();
    emailController.dispose();
    universityController.dispose();
    facultyController.dispose();
    studyProgramController.dispose();
    academicRankController.dispose();
    bioController.dispose();
    photoUrlController.dispose();
    websitePhotoUrlController.dispose();
    campusLogoUrlController.dispose();
    super.onClose();
  }
}
