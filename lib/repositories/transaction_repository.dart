import 'dart:async';
import '../helpers/database_helper.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  static final TransactionRepository instance =
      TransactionRepository._internal();
  factory TransactionRepository() => instance;
  TransactionRepository._internal();

  final DatabaseHelper _db = DatabaseHelper.instance;
  final StreamController<List<TransactionModel>> _transactionController =
      StreamController<List<TransactionModel>>.broadcast();

  Stream<List<TransactionModel>> transactionsStream(String userId) {
    _emitTransactions(userId);
    return _transactionController.stream;
  }

  Future<void> _emitTransactions(String userId) async {
    final rows = await _db.query(
      'transactions',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    final transactions = rows
        .map((row) => TransactionModel.fromMap(row))
        .toList();
    _transactionController.add(transactions);
  }

  Future<void> createTransaction(
    String userId,
    TransactionModel transaction,
  ) async {
    final id = transaction.id.isEmpty
        ? DateTime.now().millisecondsSinceEpoch.toString()
        : transaction.id;
    await _db.insert('transactions', {
      'id': id,
      'userId': userId,
      'type': transaction.type,
      'amount': transaction.amount,
      'category': transaction.category,
      'walletId': transaction.walletId,
      'date': transaction.date.millisecondsSinceEpoch,
      'description': transaction.description,
      'createdAt': transaction.createdAt.millisecondsSinceEpoch,
    });
    await _emitTransactions(userId);
  }

  Future<List<TransactionModel>> getFilteredTransactions(
    String userId, {
    String type = 'all',
  }) async {
    final rows = await _db.query(
      'transactions',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    final transactions = rows
        .map((row) => TransactionModel.fromMap(row))
        .toList();
    if (type == 'all') return transactions;
    return transactions.where((tx) => tx.type == type).toList();
  }

  Future<void> deleteTransaction(String userId, String transactionId) async {
    await _db.delete(
      'transactions',
      where: 'id = ? AND userId = ?',
      whereArgs: [transactionId, userId],
    );
    await _emitTransactions(userId);
  }

  Future<void> updateTransaction(
    String userId,
    TransactionModel transaction,
  ) async {
    await _db.update(
      'transactions',
      {
        'type': transaction.type,
        'amount': transaction.amount,
        'category': transaction.category,
        'walletId': transaction.walletId,
        'date': transaction.date.millisecondsSinceEpoch,
        'description': transaction.description,
      },
      where: 'id = ? AND userId = ?',
      whereArgs: [transaction.id, userId],
    );
    await _emitTransactions(userId);
  }
}
