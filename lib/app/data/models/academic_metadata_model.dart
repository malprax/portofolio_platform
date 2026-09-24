class ResearchMetadata {
  final String id;
  final String title;
  final String grantScheme;
  final int year;
  final String role; // 'Ketua' / 'Anggota'
  final double? fundingAmount;

  ResearchMetadata({
    required this.id,
    required this.title,
    required this.grantScheme,
    required this.year,
    required this.role,
    this.fundingAmount,
  });

  factory ResearchMetadata.fromJson(Map<String, dynamic> json) {
    final rawYear = json['year'];
    final year = rawYear is int ? rawYear : int.tryParse('$rawYear') ?? DateTime.now().year;
    final rawFunding = json['funding_amount'];
    final funding = rawFunding != null ? (rawFunding as num).toDouble() : null;

    return ResearchMetadata(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      grantScheme: json['grant_scheme'] ?? 'Hibah Nasional Dikti',
      year: year,
      role: json['role'] ?? json['peran'] ?? 'Peneliti',
      fundingAmount: funding,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'grant_scheme': grantScheme,
    'year': year,
    'role': role,
    'funding_amount': fundingAmount,
  };
}

class CommunityServiceMetadata {
  final String id;
  final String title;
  final String partnerLocation;
  final int year;
  final String? scheme;

  CommunityServiceMetadata({
    required this.id,
    required this.title,
    required this.partnerLocation,
    required this.year,
    this.scheme,
  });

  factory CommunityServiceMetadata.fromJson(Map<String, dynamic> json) {
    final rawYear = json['year'];
    final year = rawYear is int ? rawYear : int.tryParse('$rawYear') ?? DateTime.now().year;

    return CommunityServiceMetadata(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      partnerLocation: json['partner_location'] ?? 'Mitra Komunitas Mandiri',
      year: year,
      scheme: json['scheme'] ?? 'Pemberdayaan Kemitraan Masyarakat (PKM)',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'partner_location': partnerLocation,
    'year': year,
    'scheme': scheme,
  };
}

class PublicationMetadata {
  final String id;
  final String title;
  final String journalOrConference;
  final String? doi;
  final int citationCount;
  final String indexingSource; // 'Scopus Q1/Q2', 'SINTA 1/2', 'Google Scholar'

  PublicationMetadata({
    required this.id,
    required this.title,
    required this.journalOrConference,
    this.doi,
    this.citationCount = 0,
    this.indexingSource = 'Scopus',
  });

  factory PublicationMetadata.fromJson(Map<String, dynamic> json) {
    final rawCit = json['citation_count'];
    final citation = rawCit is int ? rawCit : int.tryParse('$rawCit') ?? 0;

    return PublicationMetadata(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      journalOrConference: json['journal_or_conference'] ?? 'Prosiding Ilmiah Internasional',
      doi: json['doi'],
      citationCount: citation,
      indexingSource: json['indexing_source'] ?? 'SINTA',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'journal_or_conference': journalOrConference,
    'doi': doi,
    'citation_count': citationCount,
    'indexing_source': indexingSource,
  };
}

class IprMetadata {
  final String id;
  final String title;
  final String registrationNumber;
  final String iprType; // 'Hak Cipta', 'Paten Sederhana', 'Desain Industri'
  final int year;

  IprMetadata({
    required this.id,
    required this.title,
    required this.registrationNumber,
    required this.iprType,
    required this.year,
  });

  factory IprMetadata.fromJson(Map<String, dynamic> json) {
    final rawYear = json['year'];
    final year = rawYear is int ? rawYear : int.tryParse('$rawYear') ?? DateTime.now().year;

    return IprMetadata(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      registrationNumber: json['registration_number'] ?? 'EC00202600000',
      iprType: json['ipr_type'] ?? 'Hak Cipta',
      year: year,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'registration_number': registrationNumber,
    'ipr_type': iprType,
    'year': year,
  };
}

class TeachingHistoryMetadata {
  final String id;
  final String semester;
  final String courseCode;
  final String courseName;
  final String className;
  final int creditHours;
  final String status;

  TeachingHistoryMetadata({
    required this.id,
    required this.semester,
    required this.courseCode,
    required this.courseName,
    required this.className,
    required this.creditHours,
    this.status = 'Terlapor di PDDikti',
  });

  factory TeachingHistoryMetadata.fromJson(Map<String, dynamic> json) {
    final rawHours = json['credit_hours'];
    final hours = rawHours is int ? rawHours : int.tryParse('$rawHours') ?? 3;

    return TeachingHistoryMetadata(
      id: json['id'] ?? '',
      semester: json['semester'] ?? '',
      courseCode: json['course_code'] ?? '',
      courseName: json['course_name'] ?? '',
      className: json['class_name'] ?? '',
      creditHours: hours,
      status: json['status'] ?? 'Terlapor di PDDikti',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'semester': semester,
    'course_code': courseCode,
    'course_name': courseName,
    'class_name': className,
    'credit_hours': creditHours,
    'status': status,
  };
}

class LecturerPddiktiProfile {
  final String nidn;
  final String sintaId;
  final String fullName;
  final String universityName;
  final String faculty;
  final String studyProgram;
  final String degreeLevel;
  final String employmentStatus;
  final String activeStatus;
  final String academicRank;
  final String highestDegree;
  final List<String> educationHistory;

  LecturerPddiktiProfile({
    required this.nidn,
    required this.sintaId,
    required this.fullName,
    required this.universityName,
    this.faculty = 'Teknik Komputer dan Informatika',
    required this.studyProgram,
    this.degreeLevel = 'Sarjana Terapan (D4)',
    this.employmentStatus = 'Dosen Tetap',
    this.activeStatus = 'Aktif',
    this.academicRank = 'Asisten Ahli',
    this.highestDegree = 'S2 - Magister Teknik (M.T.)',
    this.educationHistory = const [
      'S1: Universitas Hasanuddin - Sarjana Teknik (S.T) (2002 - 2008)',
      'S2: Teknik Mesin, Universitas Hasanuddin - Magister Teknik (M.T.) (2008 - 2011)',
    ],
  });

  factory LecturerPddiktiProfile.fromJson(Map<String, dynamic> json) {
    return LecturerPddiktiProfile(
      nidn: json['nidn'] ?? '',
      sintaId: json['sinta_id'] ?? '6763650',
      fullName: json['full_name'] ?? 'Aulia Sabril, S.T., M.T.',
      universityName: json['university_name'] ?? 'Universitas Negeri Makassar',
      faculty: json['faculty'] ?? 'Fakultas Teknik',
      studyProgram: json['study_program'] ?? 'Pendidikan Vokasional Mekatronika',
      degreeLevel: json['degree_level'] ?? 'Sarjana Terapan / S1',
      employmentStatus: json['employment_status'] ?? 'Dosen Tetap',
      activeStatus: json['active_status'] ?? 'Aktif',
      academicRank: json['academic_rank'] ?? 'Asisten Ahli',
      highestDegree: json['highest_degree'] ?? 'S2 - Magister Teknik (M.T.)',
      educationHistory: (json['education_history'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
          const [
            'S1: Universitas Hasanuddin - Sarjana Teknik (S.T) (2002 - 2008)',
            'S2: Teknik Mesin, Universitas Hasanuddin - Magister Teknik (M.T.) (2008 - 2011)',
          ],
    );
  }

  Map<String, dynamic> toJson() => {
    'nidn': nidn,
    'sinta_id': sintaId,
    'full_name': fullName,
    'university_name': universityName,
    'faculty': faculty,
    'study_program': studyProgram,
    'degree_level': degreeLevel,
    'employment_status': employmentStatus,
    'active_status': activeStatus,
    'academic_rank': academicRank,
    'highest_degree': highestDegree,
    'education_history': educationHistory,
  };
}

class AcademicMetadataModel {
  final String nidn;
  final String sintaId;
  final String fullName;
  final LecturerPddiktiProfile? profile;
  final List<TeachingHistoryMetadata> teachingHistories;
  final List<ResearchMetadata> researches;
  final List<CommunityServiceMetadata> communityServices;
  final List<PublicationMetadata> publications;
  final List<IprMetadata> iprs;
  final DateTime? lastSyncedAt;

  AcademicMetadataModel({
    required this.nidn,
    required this.sintaId,
    required this.fullName,
    required this.researches,
    required this.communityServices,
    required this.publications,
    required this.iprs,
    this.profile,
    this.teachingHistories = const [],
    this.lastSyncedAt,
  });

  int get totalCitations => publications.fold<int>(0, (sum, item) => sum + item.citationCount);
  int get totalItems => researches.length + communityServices.length + publications.length + iprs.length;
  int get totalTeachingHours => teachingHistories.fold<int>(0, (sum, item) => sum + item.creditHours);
  int get totalTeachingCourses => teachingHistories.length;

  factory AcademicMetadataModel.fromJson(Map<String, dynamic> json) {
    return AcademicMetadataModel(
      nidn: json['nidn'] ?? '',
      sintaId: json['sinta_id'] ?? '',
      fullName: json['full_name'] ?? '',
      profile: json['profile'] != null ? LecturerPddiktiProfile.fromJson(json['profile'] as Map<String, dynamic>) : null,
      teachingHistories: (json['teaching_histories'] as List<dynamic>? ?? [])
          .map((e) => TeachingHistoryMetadata.fromJson(e as Map<String, dynamic>))
          .toList(),
      researches: (json['researches'] as List<dynamic>? ?? [])
          .map((e) => ResearchMetadata.fromJson(e as Map<String, dynamic>))
          .toList(),
      communityServices: (json['community_services'] as List<dynamic>? ?? [])
          .map((e) => CommunityServiceMetadata.fromJson(e as Map<String, dynamic>))
          .toList(),
      publications: (json['publications'] as List<dynamic>? ?? [])
          .map((e) => PublicationMetadata.fromJson(e as Map<String, dynamic>))
          .toList(),
      iprs: (json['iprs'] as List<dynamic>? ?? [])
          .map((e) => IprMetadata.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastSyncedAt: json['last_synced_at'] != null ? DateTime.tryParse(json['last_synced_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'nidn': nidn,
    'sinta_id': sintaId,
    'full_name': fullName,
    if (profile != null) 'profile': profile!.toJson(),
    'teaching_histories': teachingHistories.map((e) => e.toJson()).toList(),
    'researches': researches.map((e) => e.toJson()).toList(),
    'community_services': communityServices.map((e) => e.toJson()).toList(),
    'publications': publications.map((e) => e.toJson()).toList(),
    'iprs': iprs.map((e) => e.toJson()).toList(),
    if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt!.toIso8601String(),
  };
}
