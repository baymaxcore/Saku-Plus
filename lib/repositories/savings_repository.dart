import 'dart:async';
import '../helpers/database_helper.dart';
import '../models/savings_model.dart';

class SavingsRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final StreamController<List<SavingsModel>> _savingsController = StreamController<List<SavingsModel>>.broadcast();

  Stream<List<SavingsModel>> savingsStream(String userId) {
    _emitSavings(userId);
    return _savingsController.stream;
  }

  Future<void> _emitSavings(String userId) async {
    final rows = await _db.query('savings', where: 'userId = ?', whereArgs: [userId], orderBy: 'createdAt ASC');
    final savings = rows.map((row) => SavingsModel.fromMap(row)).toList();
    _savingsController.add(savings);
  }

  Future<void> createSavingsGoal(String userId, SavingsModel goal) async {
    final id = goal.id.isEmpty ? DateTime.now().millisecondsSinceEpoch.toString() : goal.id;
    await _db.insert('savings', {
      'id': id,
      'userId': userId,
      'name': goal.name,
      'targetAmount': goal.targetAmount,
      'currentAmount': goal.currentAmount,
      'createdAt': goal.createdAt.millisecondsSinceEpoch,
    });
    await _emitSavings(userId);
  }

  Future<void> updateSavingsGoal(String userId, SavingsModel goal) async {
    await _db.update(
      'savings',
      goal.toMap(),
      where: 'id = ? AND userId = ?',
      whereArgs: [goal.id, userId],
    );
    await _emitSavings(userId);
  }

  Future<void> deleteSavingsGoal(String userId, String savingId) async {
    await _db.delete('savings', where: 'id = ? AND userId = ?', whereArgs: [savingId, userId]);
    await _emitSavings(userId);
  }

  Future<void> createDefaultSavings(String userId) async {
    final defaultSavings = [
      SavingsModel(id: '', name: 'Dana Darurat', targetAmount: 8000000, currentAmount: 2500000, createdAt: DateTime.now()),
      SavingsModel(id: '', name: 'Liburan', targetAmount: 5000000, currentAmount: 1800000, createdAt: DateTime.now()),
    ];
    for (var goal in defaultSavings) {
      await createSavingsGoal(userId, goal);
    }
  }
}
