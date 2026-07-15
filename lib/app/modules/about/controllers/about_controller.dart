import 'package:get/get.dart';

import '../../../data/models/professional_area_model.dart';
import '../../../data/models/professional_profile_model.dart';
import '../../../data/repositories/academic_content_repository.dart';

class AboutController extends GetxController {
  final AcademicContentRepository repository;
  final bool loadOnInit;
  AboutController({required this.repository, this.loadOnInit = true});

  final profile = Rxn<ProfessionalProfileModel>();
  final researchAreas = <ProfessionalAreaModel>[].obs;
  late final Future<void> initialLoad;

  @override
  void onInit() {
    super.onInit();
    initialLoad = loadOnInit ? loadContent() : Future<void>.value();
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
