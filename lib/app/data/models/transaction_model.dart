enum TransactionStatus { pending, settled, expired, failed }

class TransactionModel {
  final String id;
  final String invoiceNumber;
  final double baseAmount;
  final int uniqueCode;
  final double totalAmount;
  final TransactionStatus status;
  final DateTime expiresAt;

  TransactionModel({
    required this.id,
    required this.invoiceNumber,
    required this.baseAmount,
    required this.uniqueCode,
    required this.totalAmount,
    required this.status,
    required this.expiresAt,
  });
}
