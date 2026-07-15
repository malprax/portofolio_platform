import 'package:get/get.dart';

import '../../../data/models/professional_area_model.dart';
import '../../../data/models/professional_profile_model.dart';
import '../../../data/repositories/academic_content_repository.dart';

class AboutController extends GetxController {
  final AcademicContentRepository repository;
  AboutController({required this.repository});

  final profile = Rxn<ProfessionalProfileModel>();
  final researchAreas = <ProfessionalAreaModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadContent();
  }

  Future<void> loadContent() async {
    final results = await Future.wait<dynamic>([
      repository.getProfile(),
      repository.getResearchAreas(),
    ]);
    profile.value = results[0] as ProfessionalProfileModel;
    researchAreas.assignAll(results[1] as List<ProfessionalAreaModel>);
  }
}
