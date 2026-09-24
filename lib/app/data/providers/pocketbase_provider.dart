import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../models/academic_metadata_model.dart';
import '../models/lecturer_model.dart';

/// Provider Integrasi PocketBase
/// Menangani sinkronisasi online ke database server PocketBase secara aman.
class PocketbaseProvider extends GetConnect {
  static const String defaultPbUrl = 'http://127.0.0.1:8090';

  @override
  void onInit() {
    httpClient.baseUrl = defaultPbUrl;
    httpClient.timeout = const Duration(seconds: 4);
    super.onInit();
  }

  /// Sinkronisasi Profil Dosen ke Koleksi PocketBase
  Future<bool> syncLecturerProfile(LecturerModel lecturer) async {
    try {
      final res = await post(
        '/api/collections/lecturers/records',
        lecturer.toJson(),
        headers: {'Content-Type': 'application/json'},
      );
      if (res.isOk) {
        debugPrint('✅ [PocketBase] Profil dosen berhasil tersinkronisasi ke server online.');
        return true;
      }
    } catch (_) {
      debugPrint('ℹ️ [PocketBase] Mode Offline: Server PocketBase tidak terjangkau, data tersimpan di penyimpanan lokal Hive.');
    }
    return false;
  }

  /// Sinkronisasi Data Tridharma ke Koleksi PocketBase
  Future<bool> syncTridharmaActivities(AcademicMetadataModel metadata) async {
    try {
      final res = await post(
        '/api/collections/tri_dharma_activities/records',
        {
          'nidn': metadata.nidn,
          'full_name': metadata.fullName,
          'payload': jsonEncode(metadata.toJson()),
          'last_synced': DateTime.now().toIso8601String(),
        },
        headers: {'Content-Type': 'application/json'},
      );
      if (res.isOk) {
        debugPrint('✅ [PocketBase] Aktivitas Tridharma berhasil di-backup ke server online.');
        return true;
      }
    } catch (_) {
      debugPrint('ℹ️ [PocketBase] Mode Offline: Data Tridharma tetap aman di Hive/Lokal.');
    }
    return false;
  }
}
