class BudgetModel {
  final String id;
  final String category;
  final double allocated;
  final DateTime createdAt;

  BudgetModel({
    required this.id,
    required this.category,
    required this.allocated,
    required this.createdAt,
  });

  factory BudgetModel.fromMap(Map<String, dynamic> data) {
    return BudgetModel(
      id: data['id'] as String? ?? '',
      category: data['category'] as String? ?? '',
      allocated: (data['allocated'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(data['createdAt'] as int? ?? DateTime.now().millisecondsSinceEpoch),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'allocated': allocated,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
}
