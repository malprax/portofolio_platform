import 'transaction_model.dart';

class LecturerModel {
  final String id;
  final String fullName;
  final String email;
  final String nidn;
  final String universityName;
  final String faculty;
  final String studyProgram;
  final String academicRank;
  final String selectedTemplate; // 'cyber_dark', 'classic_academic', 'executive_modern'
  final String? profilePhotoUrl; // Pasfoto formal 3:4 (Portofolio / Dokumen BKD)
  final String? websitePhotoUrl; // Foto profil website full badan / potret HD
  final String? campusLogoUrl;
  final String? customBrandLogoUrl; // Logo Lab / Research Group
  final String? pddiktiCodeProdi;
  final PricingTier pricingTier;
  final String? bio;
  final bool isPro;
  final bool isLiveSync;

  LecturerModel({
    required this.id,
    required this.fullName,
    this.email = '',
    required this.nidn,
    required this.universityName,
    this.faculty = '',
    required this.studyProgram,
    required this.academicRank,
    this.selectedTemplate = 'cyber_dark',
    this.profilePhotoUrl,
    this.websitePhotoUrl,
    this.campusLogoUrl,
    this.customBrandLogoUrl,
    this.pddiktiCodeProdi,
    this.pricingTier = PricingTier.yuniorPro,
    this.bio,
    this.isPro = false,
    this.isLiveSync = false,
  });

  String get homebaseStudyProgram => studyProgram;
  String? get photoUrl => profilePhotoUrl;

  LecturerModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? nidn,
    String? universityName,
    String? faculty,
    String? studyProgram,
    String? academicRank,
    String? selectedTemplate,
    String? profilePhotoUrl,
    String? websitePhotoUrl,
    String? campusLogoUrl,
    String? customBrandLogoUrl,
    String? pddiktiCodeProdi,
    PricingTier? pricingTier,
    String? bio,
    bool? isPro,
    bool? isLiveSync,
  }) {
    return LecturerModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      nidn: nidn ?? this.nidn,
      universityName: universityName ?? this.universityName,
      faculty: faculty ?? this.faculty,
      studyProgram: studyProgram ?? this.studyProgram,
      academicRank: academicRank ?? this.academicRank,
      selectedTemplate: selectedTemplate ?? this.selectedTemplate,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      websitePhotoUrl: websitePhotoUrl ?? this.websitePhotoUrl,
      campusLogoUrl: campusLogoUrl ?? this.campusLogoUrl,
      customBrandLogoUrl: customBrandLogoUrl ?? this.customBrandLogoUrl,
      pddiktiCodeProdi: pddiktiCodeProdi ?? this.pddiktiCodeProdi,
      pricingTier: pricingTier ?? this.pricingTier,
      bio: bio ?? this.bio,
      isPro: isPro ?? this.isPro,
      isLiveSync: isLiveSync ?? this.isLiveSync,
    );
  }

  factory LecturerModel.fromJson(Map<String, dynamic> json) {
    return LecturerModel(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      nidn: json['nidn'] ?? '',
      universityName: json['university_name'] ?? '',
      faculty: json['faculty'] ?? '',
      studyProgram: json['study_program'] ?? '',
      academicRank: json['academic_rank'] ?? '',
      selectedTemplate: json['selected_template'] ?? 'cyber_dark',
      profilePhotoUrl: json['profile_photo_url'] ?? json['photo_url'],
      websitePhotoUrl: json['website_photo_url'],
      campusLogoUrl: json['campus_logo_url'],
      customBrandLogoUrl: json['custom_brand_logo_url'],
      pddiktiCodeProdi: json['pddikti_code_prodi'],
      pricingTier: PricingTier.values.firstWhere(
        (e) => e.name == json['pricing_tier'],
        orElse: () => PricingTier.yuniorPro,
      ),
      bio: json['bio'],
      isPro: json['is_pro'] ?? false,
      isLiveSync: json['is_live_sync'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'full_name': fullName,
    'email': email,
    'nidn': nidn,
    'university_name': universityName,
    'faculty': faculty,
    'study_program': studyProgram,
    'academic_rank': academicRank,
    'selected_template': selectedTemplate,
    'profile_photo_url': profilePhotoUrl,
    'website_photo_url': websitePhotoUrl,
    'campus_logo_url': campusLogoUrl,
    'custom_brand_logo_url': customBrandLogoUrl,
    'pddikti_code_prodi': pddiktiCodeProdi,
    'pricing_tier': pricingTier.name,
    'bio': bio,
    'is_pro': isPro,
    'is_live_sync': isLiveSync,
  };
}
