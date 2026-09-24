import '../models/lecturer_model.dart';
import '../models/tri_dharma_model.dart';
import '../providers/pddikti_provider.dart';

abstract class AccreditationRepository {
  Future<List<LecturerModel>> getProdiLecturers(String pddiktiCodeProdi);
  Future<Map<String, List<TriDharmaModel>>> getProdiTriDharmaBundle(String pddiktiCodeProdi);
}

class AccreditationRepositoryImpl implements AccreditationRepository {
  final PddiktiProvider provider;

  AccreditationRepositoryImpl({required this.provider});

  @override
  Future<List<LecturerModel>> getProdiLecturers(String pddiktiCodeProdi) async {
    final response = await provider.fetchLecturersByProdi(pddiktiCodeProdi);
    if (response.isOk && response.body is List) {
      final list = (response.body as List).take(15).map((e) {
        return LecturerModel(
          id: e['nidn'] ?? '',
          fullName: e['full_name'] ?? '',
          nidn: e['nidn'] ?? '',
          universityName: e['university_name'] ?? '',
          studyProgram: e['study_program'] ?? '',
          academicRank: e['academic_rank'] ?? '',
          pddiktiCodeProdi: pddiktiCodeProdi,
          isPro: true,
        );
      }).toList();
      return list;
    }
    return [];
  }

  @override
  Future<Map<String, List<TriDharmaModel>>> getProdiTriDharmaBundle(String pddiktiCodeProdi) async {
    final lecturers = await getProdiLecturers(pddiktiCodeProdi);
    final Map<String, List<TriDharmaModel>> bundle = {};

    for (var doc in lecturers) {
      bundle[doc.nidn] = [
        TriDharmaModel(
          id: 'TD-${doc.nidn}-1',
          nidn: doc.nidn,
          category: DharmaCategory.penelitian,
          title: 'Riset Terapan Sistem Komputasi & IoT di ${doc.universityName}',
          year: 2025,
          organizer: 'Hibah Dikti / BRIN',
          organizerLogoUrl: 'https://storage.portofoliodosen.id/logos/brin.png',
          isSyncedPddikti: true,
        ),
        TriDharmaModel(
          id: 'TD-${doc.nidn}-2',
          nidn: doc.nidn,
          category: DharmaCategory.pengabdian,
          title: 'Pemberdayaan Digitalisasi UMKM Berbasis Komputasi Awan',
          year: 2024,
          organizer: 'LPPM ${doc.universityName}',
          isSyncedPddikti: true,
        ),
      ];
    }
    return bundle;
  }
}
