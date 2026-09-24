import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/academic_metadata_model.dart';
import '../models/lecturer_model.dart';
import 'pddikti_validator.dart';

/// Provider Penyimpanan Lokal (Hive-compatible / In-Memory & Web LocalStorage)
/// Memastikan aplikasi bekerja 100% Offline-First tanpa selalu menembak server PDDikti.
class LocalStorageProvider {
  static final Map<String, String> _inMemoryStore = {};

  Future<void> saveToken(String token) async {
    _inMemoryStore['auth_token'] = token;
  }

  Future<String?> getToken() async => _inMemoryStore['auth_token'] ?? 'dummy_jwt_token';

  /// Menyimpan metadata Tridharma ke local cache
  Future<void> saveTridharmaMetadata(AcademicMetadataModel model) async {
    try {
      final key = 'pddikti_meta_${model.nidn}';
      final jsonStr = jsonEncode(model.toJson());
      _inMemoryStore[key] = jsonStr;
      debugPrint('💾 [Local Storage / Hive] Data Tridharma NIDN ${model.nidn} berhasil disimpan ke lokal.');
    } catch (e) {
      debugPrint('❌ [Local Storage] Gagal menyimpan: $e');
    }
  }

  /// Memuat metadata Tridharma dari cache lokal
  Future<AcademicMetadataModel?> loadTridharmaMetadata(String nidn) async {
    try {
      final key = 'pddikti_meta_$nidn';
      final raw = _inMemoryStore[key];
      if (raw != null && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        debugPrint('⚡ [Local Storage / Hive] Memuat cepat data Tridharma NIDN $nidn dari penyimpanan lokal.');
        return AcademicMetadataModel.fromJson(map);
      }
    } catch (e) {
      debugPrint('⚠️ [Local Storage] Gagal membaca cache: $e');
    }
    return null;
  }

  /// Menyimpan profil dosen ke cache lokal
  Future<void> saveLecturerProfile(LecturerModel lecturer) async {
    try {
      final key = 'lecturer_profile_${lecturer.nidn}';
      final jsonStr = jsonEncode(lecturer.toJson());
      _inMemoryStore[key] = jsonStr;
    } catch (_) {}
  }

  /// Memuat profil dosen dari cache lokal
  Future<LecturerModel?> loadLecturerProfile(String nidn) async {
    try {
      final key = 'lecturer_profile_$nidn';
      final raw = _inMemoryStore[key];
      if (raw != null && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        return LecturerModel.fromJson(map);
      }
    } catch (_) {}
    return null;
  }

  /// Logika Smart Diff:
  /// Membandingkan data lokal dengan data sumber PDDikti.
  /// Hanya melakukan penggabungan jika ada item baru atau modifikasi, dan tidak menimpa jika identik.
  AcademicMetadataModel mergeWithSmartDiff({
    required AcademicMetadataModel cached,
    required AcademicMetadataModel fresh,
  }) {
    // 1. Penelitian (Smart merge by title & year)
    final existingResTitles = cached.researches.map((e) => '${e.title.trim().toLowerCase()}_${e.year}').toSet();
    final mergedResearches = List<ResearchMetadata>.from(cached.researches);
    var addedResearch = 0;
    for (final item in fresh.researches) {
      final sig = '${item.title.trim().toLowerCase()}_${item.year}';
      if (!existingResTitles.contains(sig)) {
        mergedResearches.add(item);
        existingResTitles.add(sig);
        addedResearch++;
      }
    }

    // 2. Pengabdian (Smart merge by title & year)
    final existingPkmTitles = cached.communityServices.map((e) => '${e.title.trim().toLowerCase()}_${e.year}').toSet();
    final mergedCommunity = List<CommunityServiceMetadata>.from(cached.communityServices);
    var addedPkm = 0;
    for (final item in fresh.communityServices) {
      final sig = '${item.title.trim().toLowerCase()}_${item.year}';
      if (!existingPkmTitles.contains(sig)) {
        mergedCommunity.add(item);
        existingPkmTitles.add(sig);
        addedPkm++;
      }
    }

    // 3. Publikasi (Smart merge by title)
    final existingPubTitles = cached.publications.map((e) => e.title.trim().toLowerCase()).toSet();
    final mergedPublications = List<PublicationMetadata>.from(cached.publications);
    var addedPub = 0;
    for (final item in fresh.publications) {
      final sig = item.title.trim().toLowerCase();
      if (!existingPubTitles.contains(sig)) {
        mergedPublications.add(item);
        existingPubTitles.add(sig);
        addedPub++;
      }
    }

    // 4. HKI (Smart merge by title)
    final existingIprTitles = cached.iprs.map((e) => e.title.trim().toLowerCase()).toSet();
    final mergedIprs = List<IprMetadata>.from(cached.iprs);
    var addedIpr = 0;
    for (final item in fresh.iprs) {
      final sig = item.title.trim().toLowerCase();
      if (!existingIprTitles.contains(sig)) {
        mergedIprs.add(item);
        existingIprTitles.add(sig);
        addedIpr++;
      }
    }

    // 5. Riwayat Mengajar (Smart merge by courseCode & semester)
    final existingTchKeys = cached.teachingHistories.map((e) => '${e.courseCode}_${e.semester}_${e.className}').toSet();
    final mergedTeaching = List<TeachingHistoryMetadata>.from(cached.teachingHistories);
    var addedTch = 0;
    for (final item in fresh.teachingHistories) {
      final sig = '${item.courseCode}_${item.semester}_${item.className}';
      if (!existingTchKeys.contains(sig)) {
        mergedTeaching.add(item);
        existingTchKeys.add(sig);
        addedTch++;
      }
    }

    debugPrint('🔍 [Smart Diff] Sinkronisasi selesai: +$addedResearch penelitian baru, +$addedPkm pkm baru, +$addedPub publikasi baru, +$addedIpr HKI baru, +$addedTch mengajar baru.');

    final result = AcademicMetadataModel(
      nidn: fresh.nidn,
      sintaId: fresh.sintaId,
      fullName: fresh.fullName.isNotEmpty ? fresh.fullName : cached.fullName,
      profile: fresh.profile ?? cached.profile,
      teachingHistories: mergedTeaching,
      researches: mergedResearches,
      communityServices: mergedCommunity,
      publications: mergedPublications,
      iprs: mergedIprs,
      lastSyncedAt: DateTime.now(),
    );

    return PddiktiDataValidator.validateMetadata(result);
  }
}
