import 'legal_audit_log_model.dart';

enum TransactionStatus { pending, settled, success, expired, failed }

enum PricingTier {
  gratis,             // Rp 0 (Subdomain & Watermark)
  yuniorPro,          // Rp 49.000 (Beli Putus - BKD/Serdos No Watermark)
  seniorPro,          // Rp 399.000/tahun (Custom Domain .id/.com)
  taskforceProdi3M,   // Rp 149.000 (Siklus 3 Bulan, Maks 15 Dosen Prodi)
  taskforceProdi6M,   // Rp 249.000 (Siklus 6 Bulan, Maks 15 Dosen Prodi)
}

extension PricingTierExtension on PricingTier {
  double get price {
    switch (this) {
      case PricingTier.gratis:
        return 0;
      case PricingTier.yuniorPro:
        return 49000;
      case PricingTier.seniorPro:
        return 399000;
      case PricingTier.taskforceProdi3M:
        return 149000;
      case PricingTier.taskforceProdi6M:
        return 249000;
    }
  }

  String get displayName {
    switch (this) {
      case PricingTier.gratis:
        return 'Gratis (Watermark)';
      case PricingTier.yuniorPro:
        return 'Yunior Pro (Rp 49.000)';
      case PricingTier.seniorPro:
        return 'Senior Pro Custom Domain (Rp 399.000/th)';
      case PricingTier.taskforceProdi3M:
        return 'Taskforce Prodi 3 Bulan (Rp 149.000)';
      case PricingTier.taskforceProdi6M:
        return 'Taskforce Prodi 6 Bulan (Rp 249.000)';
    }
  }
}

class TransactionModel {
  final String id;
  final String invoiceNumber;
  final double baseAmount;
  final int uniqueCode;
  final double totalAmount;
  final TransactionStatus status;
  final DateTime expiresAt;
  final String paymentMethod;
  final String? qrPayload;
  final PricingTier pricingTier;
  final String? pddiktiCodeProdi;
  final LegalAuditLogModel? legalAuditLog;

  TransactionModel({
    required this.id,
    required this.invoiceNumber,
    required this.baseAmount,
    required this.uniqueCode,
    required this.totalAmount,
    required this.status,
    required this.expiresAt,
    this.paymentMethod = 'gopay_qris',
    this.qrPayload,
    this.pricingTier = PricingTier.yuniorPro,
    this.pddiktiCodeProdi,
    this.legalAuditLog,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] ?? '',
      invoiceNumber: json['invoice_number'] ?? '',
      baseAmount: (json['base_amount'] ?? 0).toDouble(),
      uniqueCode: json['unique_code'] ?? 0,
      totalAmount: (json['total_amount'] ?? 0).toDouble(),
      status: TransactionStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TransactionStatus.pending,
      ),
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'])
          : DateTime.now().add(const Duration(minutes: 15)),
      paymentMethod: json['payment_method'] ?? 'gopay_qris',
      qrPayload: json['qr_payload'],
      pricingTier: PricingTier.values.firstWhere(
        (e) => e.name == json['pricing_tier'],
        orElse: () => PricingTier.yuniorPro,
      ),
      pddiktiCodeProdi: json['pddikti_code_prodi'],
      legalAuditLog: json['legal_audit_log'] != null
          ? LegalAuditLogModel.fromJson(json['legal_audit_log'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'invoice_number': invoiceNumber,
    'base_amount': baseAmount,
    'unique_code': uniqueCode,
    'total_amount': totalAmount,
    'status': status.name,
    'expires_at': expiresAt.toIso8601String(),
    'payment_method': paymentMethod,
    'qr_payload': qrPayload,
    'pricing_tier': pricingTier.name,
    'pddikti_code_prodi': pddiktiCodeProdi,
    'legal_audit_log': legalAuditLog?.toJson(),
  };
}
