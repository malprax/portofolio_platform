import '../models/academic_metadata_model.dart';
import '../models/lecturer_model.dart';
import '../providers/local_storage_provider.dart';
import '../providers/pddikti_api_provider.dart';
import '../providers/pddikti_provider.dart';
import '../providers/pocketbase_provider.dart';

abstract class LecturerRepository {
  Future<LecturerModel?> getProfileByNidn(String nidn);
  Future<AcademicMetadataModel> fetchTridharmaMetadata(String nidn, [String? sintaId]);
  Future<AcademicMetadataModel?> getCachedMetadata(String nidn);
}

class LecturerRepositoryImpl implements LecturerRepository {
  final PddiktiProvider provider;
  final PddiktiApiProvider apiProvider;
  final LocalStorageProvider localStorage;
  final PocketbaseProvider pocketbase;

  LecturerRepositoryImpl({
    required this.provider,
    PddiktiApiProvider? apiProvider,
    LocalStorageProvider? localStorage,
    PocketbaseProvider? pocketbase,
  })  : apiProvider = apiProvider ?? PddiktiApiProvider(),
        localStorage = localStorage ?? LocalStorageProvider(),
        pocketbase = pocketbase ?? PocketbaseProvider();

  @override
  Future<AcademicMetadataModel?> getCachedMetadata(String nidn) async {
    return localStorage.loadTridharmaMetadata(nidn);
  }

  @override
  Future<LecturerModel?> getProfileByNidn(String nidn) async {
    // 1. Cek penyimpanan lokal terlebih dahulu (Offline-First, kecuali jika memuat nama dummy "Dosen Portofolio")
    final cached = await localStorage.loadLecturerProfile(nidn);
    if (cached != null && !cached.fullName.contains('Dosen Portofolio')) {
      return cached;
    }

    try {
      final res = await provider.fetchLecturerByNidn(nidn);
      if (res.isOk && res.body is Map<String, dynamic>) {
        final lecturer = LecturerModel.fromJson(res.body as Map<String, dynamic>);
        await localStorage.saveLecturerProfile(lecturer);
        pocketbase.syncLecturerProfile(lecturer);
        return lecturer;
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<AcademicMetadataModel> fetchTridharmaMetadata(String nidn, [String? sintaId]) async {
    // 1. Ambil data lokal jika ada (pastikan bukan data dummy "Dosen Portofolio")
    final cached = await localStorage.loadTridharmaMetadata(nidn);
    final hasValidCache = cached != null && !cached.fullName.contains('Dosen Portofolio');

    // 2. Ambil data profil dosen utama
    final pddProfile = await apiProvider.fetchPddiktiProfile(nidn);

    // 3. Tarik Tridharma langsung dari Pangkalan Data Pendidikan Tinggi (PDDikti)
    final results = await Future.wait([
      apiProvider.fetchPenelitian(nidn),
      apiProvider.fetchPengabdian(nidn),
      apiProvider.fetchPatenIpr(nidn),
      apiProvider.fetchRiwayatMengajar(nidn),
      apiProvider.fetchPublikasiKarya(nidn),
    ]);

    final researches = results[0] as List<ResearchMetadata>;
    final communityServices = results[1] as List<CommunityServiceMetadata>;
    final iprs = results[2] as List<IprMetadata>;
    final teachingHistories = results[3] as List<TeachingHistoryMetadata>;
    final publications = results[4] as List<PublicationMetadata>;

    String fullName = pddProfile.fullName;
    try {
      final profileRes = await provider.fetchLecturerByNidn(nidn);
      if (profileRes.isOk && profileRes.body is Map<String, dynamic>) {
        final fName = profileRes.body['full_name'] as String?;
        if (fName != null && fName.isNotEmpty && !fName.contains('Dosen Portofolio')) {
          fullName = fName;
        }
      }
    } catch (_) {}

    final fresh = AcademicMetadataModel(
      nidn: nidn,
      sintaId: pddProfile.sintaId,
      fullName: fullName,
      profile: pddProfile,
      teachingHistories: teachingHistories,
      researches: researches,
      communityServices: communityServices,
      publications: publications,
      iprs: iprs,
      lastSyncedAt: DateTime.now(),
    );

    // 4. Smart Diff: Jika ada data lokal valid, lakukan merge cerdas agar tidak menimpa data tanpa modifikasi
    final finalResult = hasValidCache
        ? localStorage.mergeWithSmartDiff(cached: cached, fresh: fresh)
        : fresh;

    // 5. Simpan ke lokal Hive & sync online ke PocketBase
    await localStorage.saveTridharmaMetadata(finalResult);
    pocketbase.syncTridharmaActivities(finalResult);

    return finalResult;
  }
}
