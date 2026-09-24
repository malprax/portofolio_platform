class LegalAuditLogModel {
  final DateTime termsAcceptedAt;
  final String termsVersion;
  final String userIpAddress;
  final bool disclaimerAccepted;

  LegalAuditLogModel({
    required this.termsAcceptedAt,
    this.termsVersion = 'v1.0-2026',
    this.userIpAddress = '127.0.0.1',
    this.disclaimerAccepted = true,
  });

  factory LegalAuditLogModel.fromJson(Map<String, dynamic> json) {
    return LegalAuditLogModel(
      termsAcceptedAt: json['terms_accepted_at'] != null
          ? DateTime.parse(json['terms_accepted_at'])
          : DateTime.now(),
      termsVersion: json['terms_version'] ?? 'v1.0-2026',
      userIpAddress: json['user_ip_address'] ?? '127.0.0.1',
      disclaimerAccepted: json['disclaimer_accepted'] ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'terms_accepted_at': termsAcceptedAt.toIso8601String(),
    'terms_version': termsVersion,
    'user_ip_address': userIpAddress,
    'disclaimer_accepted': disclaimerAccepted,
  };
}
