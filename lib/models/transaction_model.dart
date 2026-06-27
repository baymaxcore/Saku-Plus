class TransactionModel {
  final String id;
  final String type;
  final double amount;
  final String category;
  final String walletId;
  final DateTime date;
  final String description;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.walletId,
    required this.date,
    required this.description,
    required this.createdAt,
  });

  bool get isExpense => type == 'expense';
  bool get isIncome => type == 'income';

  factory TransactionModel.fromMap(Map<String, dynamic> data) {
    return TransactionModel(
      id: data['id'] as String? ?? '',
      type: data['type'] as String? ?? 'expense',
      amount: (data['amount'] as num?)?.toDouble() ?? 0,
      category: data['category'] as String? ?? '',
      walletId: data['walletId'] as String? ?? '',
      date: DateTime.fromMillisecondsSinceEpoch(data['date'] as int? ?? DateTime.now().millisecondsSinceEpoch),
      description: data['description'] as String? ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(data['createdAt'] as int? ?? DateTime.now().millisecondsSinceEpoch),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'amount': amount,
      'category': category,
      'walletId': walletId,
      'date': date.millisecondsSinceEpoch,
      'description': description,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
}
