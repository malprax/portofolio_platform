enum DharmaCategory { pendidikan, penelitian, pengabdian, penunjang }

class TriDharmaModel {
  final String id;
  final String userId;
  final String? nidn;
  final DharmaCategory category;
  final String title;
  final String? description;
  final int year;
  final String? organizer;
  final bool isSyncedPddikti;
  final String? proofUrl;
  final String? organizerLogoUrl;       // Logo BRIN, LPDP, Scopus, dll
  final String? certificateDocumentUrl; // Dokumen PDF bukti dukung / sertifikat

  TriDharmaModel({
    required this.id,
    this.userId = '',
    this.nidn,
    required this.category,
    required this.title,
    this.description,
    required this.year,
    String? organizer,
    String? publisherOrOrganizer,
    this.isSyncedPddikti = false,
    this.proofUrl,
    this.organizerLogoUrl,
    this.certificateDocumentUrl,
  }) : organizer = organizer ?? publisherOrOrganizer;

  String? get publisherOrOrganizer => organizer;

  factory TriDharmaModel.fromJson(Map<String, dynamic> json) {
    return TriDharmaModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      nidn: json['nidn'],
      category: DharmaCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => DharmaCategory.penelitian,
      ),
      title: json['title'] ?? '',
      description: json['description'],
      year: json['year'] ?? DateTime.now().year,
      organizer: json['organizer'] ?? json['publisher_or_organizer'],
      isSyncedPddikti: json['is_synced_pddikti'] ?? false,
      proofUrl: json['proof_url'],
      organizerLogoUrl: json['organizer_logo_url'],
      certificateDocumentUrl: json['certificate_document_url'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'nidn': nidn,
    'category': category.name,
    'title': title,
    'description': description,
    'year': year,
    'organizer': organizer,
    'publisher_or_organizer': publisherOrOrganizer,
    'is_synced_pddikti': isSyncedPddikti,
    'proof_url': proofUrl,
    'organizer_logo_url': organizerLogoUrl,
    'certificate_document_url': certificateDocumentUrl,
  };
}
