import '../models/award_model.dart';
import '../models/certification_model.dart';
import '../models/education_model.dart';
import '../models/intellectual_property_model.dart';
import '../models/professional_area_model.dart';
import '../models/professional_experience_model.dart';
import '../models/professional_profile_model.dart';
import '../models/publication_model.dart';
import '../models/teaching_area_model.dart';
import '../providers/academic_content_provider.dart';

class AcademicContentRepository {
  final AcademicContentProvider provider;
  const AcademicContentRepository({required this.provider});

  Future<ProfessionalProfileModel> getProfile() async =>
      ProfessionalProfileModel.fromJson(
        await provider.loadObject('profile.json'),
      );

  Future<List<EducationModel>> getEducation() => _load(
    'education.json',
    EducationModel.fromJson,
    (item) => item.id,
    (item) => item.sortOrder,
  );
  Future<List<ProfessionalExperienceModel>> getExperience() => _load(
    'experience.json',
    ProfessionalExperienceModel.fromJson,
    (item) => item.id,
    (item) => item.sortOrder,
  );
  Future<List<ProfessionalAreaModel>> getResearchAreas() => _load(
    'research_areas.json',
    ProfessionalAreaModel.fromJson,
    (item) => item.id,
    (item) => item.sortOrder,
  );
  Future<List<PublicationModel>> getPublications() => _load(
    'publications.json',
    PublicationModel.fromJson,
    (item) => item.id,
    (item) => item.sortOrder,
  );
  Future<List<IntellectualPropertyModel>> getIntellectualProperty() => _load(
    'intellectual_property.json',
    IntellectualPropertyModel.fromJson,
    (item) => item.id,
    (item) => item.sortOrder,
  );
  Future<List<TeachingAreaModel>> getTeaching() => _load(
    'teaching.json',
    TeachingAreaModel.fromJson,
    (item) => item.id,
    (item) => item.sortOrder,
  );
  Future<List<CertificationModel>> getCertifications() => _load(
    'certifications.json',
    CertificationModel.fromJson,
    (item) => item.id,
    (item) => item.sortOrder,
  );
  Future<List<AwardModel>> getAwards() => _load(
    'awards.json',
    AwardModel.fromJson,
    (item) => item.id,
    (item) => item.sortOrder,
  );

  Future<List<T>> _load<T>(
    String fileName,
    T Function(Map<String, dynamic>) parse,
    String Function(T) id,
    int Function(T) order,
  ) async {
    final result = (await provider.loadList(
      fileName,
    )).map(parse).where((item) => id(item).isNotEmpty).toList();
    result.sort((first, second) => order(first).compareTo(order(second)));
    return result;
  }
}
