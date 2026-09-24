import '../models/academic_metadata_model.dart';
import 'pddikti_formatter.dart';

/// Hasil pembungkusan validasi (Success / Error / Warning)
class ValidationResult<T> {
  final bool isValid;
  final T value;
  final String? errorMessage;
  final String? warningMessage;

  const ValidationResult({
    required this.isValid,
    required this.value,
    this.errorMessage,
    this.warningMessage,
  });

  factory ValidationResult.success(T value, [String? warning]) {
    return ValidationResult(
      isValid: true,
      value: value,
      warningMessage: warning,
    );
  }

  factory ValidationResult.failure(T fallbackValue, String errorMessage) {
    return ValidationResult(
      isValid: false,
      value: fallbackValue,
      errorMessage: errorMessage,
    );
  }
}

/// Validator & Sanitizer Komprehensif Data PDDikti, SINTA, dan Tri Dharma
class PddiktiDataValidator {
  PddiktiDataValidator._();

  static const List<String> standardAcademicRanks = [
    'Tenaga Pengajar',
    'Asisten Ahli',
    'Lektor',
    'Lektor Kepala',
    'Guru Besar',
  ];

  static const Set<String> _dummyStrings = {
    '',
    '-',
    '--',
    'null',
    'undefined',
    'none',
    'dosen portofolio',
    'dosen terdaftar',
    'universitas portofolio',
    'perguruan tinggi',
  };

  /// Validasi ketat NIDN resmi Indonesia:
  /// - Harus 10 digit numerik
  /// - Tanggal lahir (digit 3-4): 01 - 31
  /// - Bulan lahir (digit 5-6): 01 - 12
  static ValidationResult<String> validateNidn(String? rawNidn) {
    if (rawNidn == null) {
      return ValidationResult.failure('', 'NIDN tidak boleh kosong.');
    }
    final clean = rawNidn.trim().replaceAll(RegExp(r'[\s\.\-]'), '');
    if (clean.isEmpty) {
      return ValidationResult.failure('', 'NIDN tidak boleh kosong.');
    }

    if (!RegExp(r'^\d+$').hasMatch(clean)) {
      return ValidationResult.failure(clean, 'NIDN hanya boleh memuat angka numerik tanpa huruf atau simbol.');
    }

    if (clean.length != 10) {
      return ValidationResult.failure(
        clean,
        'NIDN harus tepat 10 digit angka (ditemukan ${clean.length} digit).',
      );
    }

    // Validasi semantik tanggal & bulan lahir dalam struktur NIDN
    final dayStr = clean.substring(2, 4);
    final monthStr = clean.substring(4, 6);
    final day = int.tryParse(dayStr) ?? 0;
    final month = int.tryParse(monthStr) ?? 0;

    if (day < 1 || day > 31) {
      return ValidationResult.failure(
        clean,
        'Digit ke-3 & ke-4 NIDN ($dayStr) harus berupa tanggal lahir yang valid (01-31).',
      );
    }

    if (month < 1 || month > 12) {
      return ValidationResult.failure(
        clean,
        'Digit ke-5 & ke-6 NIDN ($monthStr) harus berupa bulan lahir yang valid (01-12).',
      );
    }

    return ValidationResult.success(clean);
  }

  /// Validasi SINTA Author ID
  static ValidationResult<String> validateSintaId(String? rawSintaId) {
    if (rawSintaId == null || rawSintaId.trim().isEmpty) {
      return ValidationResult.success('', 'SINTA ID tidak diisi.');
    }
    final clean = rawSintaId.trim().replaceAll(RegExp(r'[\s\-]'), '');
    if (!RegExp(r'^\d+$').hasMatch(clean)) {
      return ValidationResult.failure(clean, 'SINTA ID harus berupa digit angka.');
    }
    if (clean.length < 5 || clean.length > 10) {
      return ValidationResult.failure(clean, 'SINTA ID umumnya terdiri atas 5 hingga 10 digit angka.');
    }
    return ValidationResult.success(clean);
  }

  /// Validasi dan standardisasi Jabatan Fungsional / Pangkat Akademik
  static String validateAcademicRank(String? rawRank, {String fallback = 'Lektor'}) {
    if (rawRank == null || rawRank.trim().isEmpty) return fallback;
    final clean = rawRank.trim().toLowerCase();

    if (clean.contains('guru besar') || clean.contains('profesor') || clean.contains('prof.')) {
      return 'Guru Besar';
    }
    if (clean.contains('lektor kepala')) {
      return 'Lektor Kepala';
    }
    if (clean.contains('lektor')) {
      return 'Lektor';
    }
    if (clean.contains('asisten ahli')) {
      return 'Asisten Ahli';
    }
    if (clean.contains('tenaga pengajar') || clean.contains('pengajar')) {
      return 'Tenaga Pengajar';
    }

    // Jika format tidak baku, coba Title Case jika tidak kosong
    final formatted = PddiktiFormatter.toTitleCase(rawRank.trim());
    return formatted.isNotEmpty ? formatted : fallback;
  }

  /// Validasi dan sanitasi nama Perguruan Tinggi
  static String validateUniversity(String? rawUniv, {String fallback = 'Universitas Terdaftar'}) {
    if (rawUniv == null || rawUniv.trim().isEmpty) return fallback;
    final clean = rawUniv.trim();
    if (_dummyStrings.contains(clean.toLowerCase())) return fallback;

    // Normalisasi Title Case dengan penanganan akronim baku
    final title = PddiktiFormatter.toTitleCase(clean);
    return _preserveAcronyms(title);
  }

  /// Validasi dan sanitasi nama Program Studi
  static String validateStudyProgram(String? rawProdi, {String fallback = 'Program Studi'}) {
    if (rawProdi == null || rawProdi.trim().isEmpty) return fallback;
    final clean = rawProdi.trim();
    if (_dummyStrings.contains(clean.toLowerCase())) return fallback;

    final title = PddiktiFormatter.toTitleCase(clean);
    return _preserveAcronyms(title);
  }

  /// Validasi nama lengkap dosen
  static String validateFullName(String? rawName, {String? fallback}) {
    if (rawName == null || rawName.trim().isEmpty) {
      return fallback != null && fallback.isNotEmpty ? fallback : 'Dosen Terdaftar';
    }
    final clean = rawName.trim();
    if (_dummyStrings.contains(clean.toLowerCase())) {
      return fallback != null && fallback.isNotEmpty ? fallback : 'Dosen Terdaftar';
    }
    return clean;
  }

  /// Validasi, filtering anomali, deduplikasi, dan pengurutan riwayat pendidikan
  static List<Map<String, dynamic>> validateEducationHistory(List<Map<String, dynamic>> rawList) {
    if (rawList.isEmpty) return [];

    final validEntries = <Map<String, dynamic>>[];
    final seenSignatures = <String>{};
    final currentYear = DateTime.now().year;

    for (final item in rawList) {
      final jenjang = (item['jenjang'] ?? '').toString().trim().toUpperCase();
      final pt = (item['nama_pt'] ?? item['perguruan_tinggi'] ?? '').toString().trim();
      final prodi = (item['nama_prodi'] ?? item['program_studi'] ?? '').toString().trim();
      final gelar = (item['singkatan_gelar'] ?? item['gelar_akademik'] ?? '').toString().trim();

      // Eliminasi entri yang kosong atau dummy
      if (jenjang.isEmpty && pt.isEmpty && prodi.isEmpty) continue;
      if (_dummyStrings.contains(pt.toLowerCase()) && jenjang.isEmpty) continue;

      var tahunMasuk = int.tryParse('${item['tahun_masuk']}') ?? 0;
      var tahunLulus = int.tryParse('${item['tahun_lulus']}') ?? 0;

      // Sanitasi rentang tahun
      if (tahunMasuk > 0 && (tahunMasuk < 1950 || tahunMasuk > currentYear + 5)) {
        tahunMasuk = 0;
      }
      if (tahunLulus > 0 && (tahunLulus < 1950 || tahunLulus > currentYear + 5)) {
        tahunLulus = 0;
      }
      // Jika tahun lulus lebih kecil dari tahun masuk, tukar
      if (tahunMasuk > 0 && tahunLulus > 0 && tahunLulus < tahunMasuk) {
        final tmp = tahunMasuk;
        tahunMasuk = tahunLulus;
        tahunLulus = tmp;
      }

      // Deduplikasi: hindari pencatatan ijazah/jenjang ganda yang identik
      final sig = '${jenjang}_${pt.toLowerCase()}_${prodi.toLowerCase()}_$tahunLulus';
      if (seenSignatures.contains(sig)) continue;
      seenSignatures.add(sig);

      validEntries.add({
        'jenjang': jenjang.isNotEmpty ? jenjang : 'S1',
        'nama_pt': pt.isNotEmpty ? _preserveAcronyms(PddiktiFormatter.toTitleCase(pt)) : 'Perguruan Tinggi',
        'nama_prodi': prodi.isNotEmpty ? _preserveAcronyms(PddiktiFormatter.toTitleCase(prodi)) : '',
        'singkatan_gelar': gelar,
        'tahun_masuk': tahunMasuk > 0 ? tahunMasuk : null,
        'tahun_lulus': tahunLulus > 0 ? tahunLulus : null,
      });
    }

    // Urutkan secara kronologis dan hierarkis
    validEntries.sort(PddiktiFormatter.compareStudyHistory);
    return validEntries;
  }

  /// Validasi riwayat mengajar (deduplikasi & sanitasi SKS)
  static List<TeachingHistoryMetadata> validateTeachingList(List<TeachingHistoryMetadata> list) {
    if (list.isEmpty) return [];

    final cleanList = <TeachingHistoryMetadata>[];
    final seenKeys = <String>{};

    for (final item in list) {
      final courseName = item.courseName.trim();
      final courseCode = item.courseCode.trim().toUpperCase();
      final semester = item.semester.trim();
      final className = item.className.trim();

      // Eliminasi entri jika nama matakuliah tidak valid
      if (courseName.isEmpty || _dummyStrings.contains(courseName.toLowerCase())) continue;

      // Sanitasi SKS: wajarnya 1 hingga 12 SKS
      int sks = item.creditHours;
      if (sks <= 0 || sks > 12) {
        sks = 3; // Default standar beban SKS
      }

      // Deduplikasi per matakuliah, semester, dan kelas
      final sig = '${courseCode}_${semester.toLowerCase()}_${className.toLowerCase()}';
      if (seenKeys.contains(sig)) continue;
      seenKeys.add(sig);

      cleanList.add(TeachingHistoryMetadata(
        id: item.id.isNotEmpty ? item.id : 'tch-${cleanList.length + 1}',
        semester: semester.isNotEmpty ? semester : 'Semester Terlapor',
        courseCode: courseCode.isNotEmpty ? courseCode : 'MK',
        courseName: PddiktiFormatter.toTitleCase(courseName),
        className: className.isNotEmpty ? className : 'Kelas Utama',
        creditHours: sks,
        status: item.status.isNotEmpty ? item.status : 'Terlapor di PDDikti',
      ));
    }

    return cleanList;
  }

  /// Validasi penelitian (filtering judul kosong & sanitasi tahun/dana)
  static List<ResearchMetadata> validateResearchList(List<ResearchMetadata> list) {
    if (list.isEmpty) return [];

    final cleanList = <ResearchMetadata>[];
    final seenKeys = <String>{};
    final currentYear = DateTime.now().year;

    for (final item in list) {
      final title = item.title.trim();
      if (title.length < 4 || _dummyStrings.contains(title.toLowerCase())) continue;

      var year = item.year;
      if (year < 1980 || year > currentYear + 1) {
        year = currentYear;
      }

      var role = item.role.trim();
      if (role.isEmpty || role.toLowerCase() == 'peneliti') {
        role = 'Ketua Peneliti';
      } else {
        role = PddiktiFormatter.toTitleCase(role);
      }

      double? funding = item.fundingAmount;
      if (funding != null && funding < 0) {
        funding = 0;
      }

      // Deduplikasi berdasarkan judul dan tahun
      final sig = '${title.toLowerCase()}_$year';
      if (seenKeys.contains(sig)) continue;
      seenKeys.add(sig);

      cleanList.add(ResearchMetadata(
        id: item.id.isNotEmpty ? item.id : 'res-${cleanList.length + 1}',
        title: title,
        grantScheme: item.grantScheme.trim().isNotEmpty ? item.grantScheme.trim() : 'Penelitian Terdaftar di PDDikti',
        year: year,
        role: role,
        fundingAmount: funding,
      ));
    }

    return cleanList;
  }

  /// Validasi pengabdian kepada masyarakat (PkM)
  static List<CommunityServiceMetadata> validateCommunityServiceList(List<CommunityServiceMetadata> list) {
    if (list.isEmpty) return [];

    final cleanList = <CommunityServiceMetadata>[];
    final seenKeys = <String>{};
    final currentYear = DateTime.now().year;

    for (final item in list) {
      final title = item.title.trim();
      if (title.length < 4 || _dummyStrings.contains(title.toLowerCase())) continue;

      var year = item.year;
      if (year < 1980 || year > currentYear + 1) {
        year = currentYear;
      }

      final partner = item.partnerLocation.trim();

      final sig = '${title.toLowerCase()}_$year';
      if (seenKeys.contains(sig)) continue;
      seenKeys.add(sig);

      cleanList.add(CommunityServiceMetadata(
        id: item.id.isNotEmpty ? item.id : 'pkm-${cleanList.length + 1}',
        title: title,
        partnerLocation: partner.isNotEmpty ? partner : 'Mitra Pengabdian',
        year: year,
        scheme: item.scheme?.trim().isNotEmpty == true ? item.scheme!.trim() : 'Pengabdian Kepada Masyarakat (PkM)',
      ));
    }

    return cleanList;
  }

  /// Validasi publikasi ilmiah & sitasi
  static List<PublicationMetadata> validatePublicationList(List<PublicationMetadata> list) {
    if (list.isEmpty) return [];

    final cleanList = <PublicationMetadata>[];
    final seenKeys = <String>{};

    for (final item in list) {
      final title = item.title.trim();
      if (title.length < 4 || _dummyStrings.contains(title.toLowerCase())) continue;

      final sig = item.id.isNotEmpty
          ? item.id
          : '${title.toLowerCase().replaceAll(RegExp(r'\s+'), ' ')}_${item.journalOrConference.toLowerCase().trim()}';
      if (seenKeys.contains(sig)) continue;
      seenKeys.add(sig);

      var citations = item.citationCount;
      if (citations < 0) citations = 0;

      var indexing = item.indexingSource.trim();
      if (indexing.isEmpty) indexing = 'SINTA Terverifikasi';

      cleanList.add(PublicationMetadata(
        id: item.id.isNotEmpty ? item.id : 'pub-${cleanList.length + 1}',
        title: title,
        journalOrConference: item.journalOrConference.trim().isNotEmpty ? item.journalOrConference.trim() : 'Publikasi Ilmiah',
        doi: item.doi?.trim().isNotEmpty == true ? item.doi!.trim() : null,
        citationCount: citations,
        indexingSource: indexing,
      ));
    }

    return cleanList;
  }

  /// Validasi HKI & Paten
  static List<IprMetadata> validateIprList(List<IprMetadata> list) {
    if (list.isEmpty) return [];

    final cleanList = <IprMetadata>[];
    final seenKeys = <String>{};
    final currentYear = DateTime.now().year;

    for (final item in list) {
      final title = item.title.trim();
      if (title.length < 4 || _dummyStrings.contains(title.toLowerCase())) continue;

      var reg = item.registrationNumber.trim();
      if (reg.isEmpty) {
        reg = 'REG-${cleanList.length + 1}';
      }

      var year = item.year;
      if (year < 1980 || year > currentYear + 1) {
        year = currentYear;
      }

      // Standardisasi jenis HKI
      var iprType = item.iprType.trim();
      final lowerType = iprType.toLowerCase();
      if (lowerType.contains('paten')) {
        iprType = lowerType.contains('sederhana') ? 'Paten Sederhana' : 'Paten';
      } else if (lowerType.contains('cipta')) {
        iprType = 'Hak Cipta';
      } else if (lowerType.contains('desain')) {
        iprType = 'Desain Industri';
      } else if (lowerType.contains('merek')) {
        iprType = 'Merek';
      } else if (iprType.isEmpty) {
        iprType = 'Hak Cipta';
      }

      final sig = reg != 'REG-${cleanList.length + 1}' ? reg.toLowerCase() : '${title.toLowerCase()}_$year';
      if (seenKeys.contains(sig)) continue;
      seenKeys.add(sig);

      cleanList.add(IprMetadata(
        id: item.id.isNotEmpty ? item.id : 'ipr-${cleanList.length + 1}',
        title: title,
        registrationNumber: reg,
        iprType: iprType,
        year: year,
      ));
    }

    return cleanList;
  }

  /// Validasi agregat menyeluruh untuk AcademicMetadataModel
  static AcademicMetadataModel validateMetadata(AcademicMetadataModel model) {
    final nidnRes = validateNidn(model.nidn);
    final validNidn = nidnRes.value.isNotEmpty ? nidnRes.value : model.nidn;

    return AcademicMetadataModel(
      nidn: validNidn,
      sintaId: model.sintaId.trim(),
      fullName: validateFullName(model.fullName),
      profile: model.profile != null ? validateProfile(model.profile!) : null,
      teachingHistories: validateTeachingList(model.teachingHistories),
      researches: validateResearchList(model.researches),
      communityServices: validateCommunityServiceList(model.communityServices),
      publications: validatePublicationList(model.publications),
      iprs: validateIprList(model.iprs),
      lastSyncedAt: model.lastSyncedAt ?? DateTime.now(),
    );
  }

  /// Validasi profil PDDikti dosen
  static LecturerPddiktiProfile validateProfile(LecturerPddiktiProfile profile) {
    final cleanNidn = validateNidn(profile.nidn).value;
    final validNidn = cleanNidn.isNotEmpty ? cleanNidn : profile.nidn;

    return LecturerPddiktiProfile(
      nidn: validNidn,
      sintaId: profile.sintaId.trim(),
      fullName: validateFullName(profile.fullName),
      universityName: validateUniversity(profile.universityName),
      faculty: profile.faculty.trim().isNotEmpty ? profile.faculty.trim() : 'Fakultas',
      studyProgram: validateStudyProgram(profile.studyProgram),
      degreeLevel: profile.degreeLevel.trim().isNotEmpty ? profile.degreeLevel.trim() : 'Sarjana Terapan / S1',
      employmentStatus: profile.employmentStatus.trim().isNotEmpty ? profile.employmentStatus.trim() : 'Dosen Tetap',
      activeStatus: profile.activeStatus.trim().isNotEmpty ? profile.activeStatus.trim() : 'Aktif',
      academicRank: validateAcademicRank(profile.academicRank),
      highestDegree: profile.highestDegree.trim().isNotEmpty ? profile.highestDegree.trim() : 'S2',
      educationHistory: profile.educationHistory,
    );
  }

  /// Mempertahankan kapitalisasi akronim baku
  static String _preserveAcronyms(String text) {
    const acronyms = {
      'Unm': 'UNM',
      'Ui': 'UI',
      'Itb': 'ITB',
      'Ugm': 'UGM',
      'Its': 'ITS',
      'Unhas': 'UNHAS',
      'Undip': 'UNDIP',
      'Unair': 'UNAIR',
      'Usu': 'USU',
      'Unpad': 'UNPAD',
      'Upi': 'UPI',
      'Unj': 'UNJ',
      'Uny': 'UNY',
      'Unnes': 'UNNES',
      'Pt': 'PT',
      'Ptn': 'PTN',
      'Pts': 'PTS',
      'Dki': 'DKI',
      'Di': 'DI',
      'Ri': 'RI',
    };

    var result = text;
    acronyms.forEach((pattern, replacement) {
      result = result.replaceAll(RegExp('\\b$pattern\\b'), replacement);
    });
    return result;
  }
}
