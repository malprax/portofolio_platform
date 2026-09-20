import '../models/transaction_model.dart';

abstract class PaymentRepository {
  Future<TransactionModel> createUniqueCodeTransaction(double baseAmount);
  Future<TransactionStatus> checkStatus(String transactionId);
}

class PaymentRepositoryImpl implements PaymentRepository {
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
    );
  }

  @override
  Future<TransactionStatus> checkStatus(String transactionId) async {
    return TransactionStatus.pending;
  }
}
