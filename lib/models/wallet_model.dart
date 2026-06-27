class WalletModel {
  final String id;
  final String name;
  final String type;
  final double balance;
  final DateTime createdAt;

  WalletModel({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.createdAt,
  });

  factory WalletModel.fromMap(Map<String, dynamic> data) {
    return WalletModel(
      id: data['id'] as String? ?? '',
      name: data['name'] as String? ?? '',
      type: data['type'] as String? ?? 'cash',
      balance: (data['balance'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(data['createdAt'] as int? ?? DateTime.now().millisecondsSinceEpoch),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'balance': balance,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
}
