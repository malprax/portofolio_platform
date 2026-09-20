class LecturerModel {
  final String id;
  final String fullName;
  final String nidn;
  final String universityName;
  final String studyProgram;
  final String academicRank;
  final bool isPro;

  LecturerModel({
    required this.id,
    required this.fullName,
    required this.nidn,
    required this.universityName,
    required this.studyProgram,
    required this.academicRank,
    this.isPro = false,
  });

  factory LecturerModel.fromJson(Map<String, dynamic> json) {
    return LecturerModel(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? '',
      nidn: json['nidn'] ?? '',
      universityName: json['university_name'] ?? '',
      studyProgram: json['study_program'] ?? '',
      academicRank: json['academic_rank'] ?? '',
      isPro: json['is_pro'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'full_name': fullName,
    'nidn': nidn,
    'university_name': universityName,
    'study_program': studyProgram,
    'academic_rank': academicRank,
    'is_pro': isPro,
  };
}
