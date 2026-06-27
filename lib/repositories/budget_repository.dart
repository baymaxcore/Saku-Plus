import 'dart:async';
import '../helpers/database_helper.dart';
import '../models/budget_model.dart';

class BudgetRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final StreamController<List<BudgetModel>> _budgetController = StreamController<List<BudgetModel>>.broadcast();

  Stream<List<BudgetModel>> budgetsStream(String userId) {
    _emitBudgets(userId);
    return _budgetController.stream;
  }

  Future<void> _emitBudgets(String userId) async {
    final rows = await _db.query('budgets', where: 'userId = ?', whereArgs: [userId], orderBy: 'createdAt ASC');
    final budgets = rows.map((row) => BudgetModel.fromMap(row)).toList();
    _budgetController.add(budgets);
  }

  Future<void> createBudget(String userId, BudgetModel budget) async {
    final id = budget.id.isEmpty ? DateTime.now().millisecondsSinceEpoch.toString() : budget.id;
    await _db.insert('budgets', {
      'id': id,
      'userId': userId,
      'category': budget.category,
      'allocated': budget.allocated,
      'createdAt': budget.createdAt.millisecondsSinceEpoch,
    });
    await _emitBudgets(userId);
  }

  Future<void> updateBudget(String userId, BudgetModel budget) async {
    await _db.update(
      'budgets',
      budget.toMap(),
      where: 'id = ? AND userId = ?',
      whereArgs: [budget.id, userId],
    );
    await _emitBudgets(userId);
  }

  Future<void> deleteBudget(String userId, String budgetId) async {
    await _db.delete('budgets', where: 'id = ? AND userId = ?', whereArgs: [budgetId, userId]);
    await _emitBudgets(userId);
  }

  Future<void> createDefaultBudgets(String userId) async {
    final defaultBudgets = [
      BudgetModel(id: '', category: 'Makanan', allocated: 1000000, createdAt: DateTime.now()),
      BudgetModel(id: '', category: 'Transportasi', allocated: 500000, createdAt: DateTime.now()),
      BudgetModel(id: '', category: 'Kuliah', allocated: 800000, createdAt: DateTime.now()),
    ];
    for (var budget in defaultBudgets) {
      await createBudget(userId, budget);
    }
  }
}
