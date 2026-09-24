import '../models/legal_audit_log_model.dart';
import '../models/transaction_model.dart';

abstract class PaymentRepository {
  Future<TransactionModel> createTierTransaction({
    required PricingTier tier,
    LegalAuditLogModel? auditLog,
    String? pddiktiCodeProdi,
  });

  Future<TransactionModel> createUniqueCodeTransaction(double baseAmount);
  Future<TransactionStatus> checkStatus(String transactionId);
}

class PaymentRepositoryImpl implements PaymentRepository {
  @override
  Future<TransactionModel> createTierTransaction({
    required PricingTier tier,
    LegalAuditLogModel? auditLog,
    String? pddiktiCodeProdi,
  }) async {
    final baseAmount = tier.price;
    final uniqueCode = 100 + (DateTime.now().millisecondsSinceEpoch % 899);
    final totalAmount = baseAmount > 0 ? baseAmount + uniqueCode : 0.0;

    return TransactionModel(
      id: 'TX-${DateTime.now().millisecondsSinceEpoch}',
      invoiceNumber: 'INV-${tier.name.toUpperCase()}-${DateTime.now().millisecondsSinceEpoch}',
      baseAmount: baseAmount,
      uniqueCode: baseAmount > 0 ? uniqueCode : 0,
      totalAmount: totalAmount,
      status: baseAmount == 0 ? TransactionStatus.settled : TransactionStatus.pending,
      expiresAt: DateTime.now().add(const Duration(minutes: 15)),
      pricingTier: tier,
      pddiktiCodeProdi: pddiktiCodeProdi,
      legalAuditLog: auditLog,
    );
  }

  @override
  Future<TransactionModel> createUniqueCodeTransaction(double baseAmount) async {
    final uniqueCode = 100 + (DateTime.now().millisecondsSinceEpoch % 900);
    return TransactionModel(
      id: 'TX-${DateTime.now().millisecondsSinceEpoch}',
      invoiceNumber: 'INV-${DateTime.now().millisecondsSinceEpoch}',
      baseAmount: baseAmount,
      uniqueCode: uniqueCode,
      totalAmount: baseAmount + uniqueCode,
      status: TransactionStatus.pending,
      expiresAt: DateTime.now().add(const Duration(minutes: 15)),
      pricingTier: PricingTier.yuniorPro,
    );
  }

  @override
  Future<TransactionStatus> checkStatus(String transactionId) async {
    return TransactionStatus.pending;
  }
}
