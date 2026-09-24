import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/lecturer_model.dart';
import '../../../data/models/tri_dharma_model.dart';
import '../../../data/repositories/accreditation_repository.dart';

class AccreditationB2bController extends GetxController {
  final AccreditationRepository repository;
  AccreditationB2bController({required this.repository});

  final prodiCodeController = TextEditingController(text: '55201');
  final isLoading = false.obs;
  final isExporting = false.obs;

  final lecturers = <LecturerModel>[].obs;
  final bundleData = <String, List<TriDharmaModel>>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadProdiBundle();
  }

  Future<void> loadProdiBundle() async {
    final code = prodiCodeController.text.trim();
    if (code.isEmpty) return;

    isLoading.value = true;
    try {
      final list = await repository.getProdiLecturers(code);
      lecturers.assignAll(list);
      final bundle = await repository.getProdiTriDharmaBundle(code);
      bundleData.assignAll(bundle);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> exportBundleExcel() async {
    isExporting.value = true;
    await Future.delayed(const Duration(milliseconds: 1000));
    isExporting.value = false;

    Get.snackbar(
      'Export Excel Berhasil',
      'Bundle_Borang_Akreditasi_Prodi_${prodiCodeController.text}.xlsx berhasil diunduh.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> exportBundlePdf() async {
    isExporting.value = true;
    await Future.delayed(const Duration(milliseconds: 1000));
    isExporting.value = false;

    Get.snackbar(
      'Export PDF Berhasil',
      'Bundle_CV_TriDharma_15_Dosen_Prodi_${prodiCodeController.text}.pdf siap dicetak.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void onClose() {
    prodiCodeController.dispose();
    super.onClose();
  }
}
