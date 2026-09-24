import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/tri_dharma_model.dart';
import '../../../data/providers/media_storage_provider.dart';
import '../../../data/repositories/tri_dharma_repository.dart';

class PortfolioCrudController extends GetxController {
  final ITriDharmaRepository repository;
  final MediaStorageProvider mediaProvider;

  PortfolioCrudController({
    required this.repository,
    required this.mediaProvider,
  });

  final activities = <TriDharmaModel>[].obs;
  final isLoading = false.obs;

  // Form Controllers
  final titleController = TextEditingController();
  final yearController = TextEditingController(text: '2026');
  final organizerController = TextEditingController();
  final descriptionController = TextEditingController();
  final selectedCategory = DharmaCategory.penelitian.obs;

  // Media URLs
  final profilePhotoUrl = RxnString();
  final campusLogoUrl = RxnString();
  final organizerLogoUrl = RxnString();
  final isUploading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadActivities();
  }

  Future<void> loadActivities() async {
    isLoading.value = true;
    try {
      final list = await repository.getActivities('current-lecturer');
      activities.assignAll(list);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> uploadPhoto(MediaCropRatio ratio) async {
    isUploading.value = true;
    try {
      final url = await mediaProvider.uploadMedia(
        fileName: 'profile_3x4.jpg',
        bytes: [0, 1, 2],
        cropRatio: ratio,
      );
      profilePhotoUrl.value = url;
      Get.snackbar('Upload Berhasil', 'Foto profil berhasil disimpan.', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isUploading.value = false;
    }
  }

  Future<void> uploadCampusLogo() async {
    isUploading.value = true;
    try {
      final url = await mediaProvider.uploadMedia(
        fileName: 'campus_logo.png',
        bytes: [0, 1, 2],
        cropRatio: MediaCropRatio.ratio1x1,
      );
      campusLogoUrl.value = url;
      Get.snackbar('Upload Berhasil', 'Logo kampus berhasil disimpan.', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isUploading.value = false;
    }
  }

  Future<void> uploadOrganizerLogo() async {
    isUploading.value = true;
    try {
      final url = await mediaProvider.uploadMedia(
        fileName: 'organizer_mitra.png',
        bytes: [0, 1, 2],
        cropRatio: MediaCropRatio.ratioFree,
      );
      organizerLogoUrl.value = url;
      Get.snackbar('Upload Berhasil', 'Logo mitra/organizer tersimpan.', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isUploading.value = false;
    }
  }

  void addActivity() {
    if (titleController.text.trim().isEmpty) {
      Get.snackbar('Peringatan', 'Judul kegiatan Tri Dharma wajib diisi.', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final newActivity = TriDharmaModel(
      id: 'TD-${DateTime.now().millisecondsSinceEpoch}',
      category: selectedCategory.value,
      title: titleController.text.trim(),
      year: int.tryParse(yearController.text) ?? DateTime.now().year,
      organizer: organizerController.text.trim(),
      description: descriptionController.text.trim(),
      organizerLogoUrl: organizerLogoUrl.value,
      isSyncedPddikti: false,
    );

    activities.insert(0, newActivity);
    titleController.clear();
    organizerController.clear();
    descriptionController.clear();
    organizerLogoUrl.value = null;

    Get.snackbar('Tersimpan', 'Kegiatan Tri Dharma berhasil ditambahkan.', snackPosition: SnackPosition.BOTTOM);
  }

  void removeActivity(String id) {
    activities.removeWhere((item) => item.id == id);
  }

  @override
  void onClose() {
    titleController.dispose();
    yearController.dispose();
    organizerController.dispose();
    descriptionController.dispose();
    super.onClose();
  }
}
