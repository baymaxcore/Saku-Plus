import 'dart:async';
import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../repositories/transaction_repository.dart';

class ReportViewModel extends ChangeNotifier {
  final TransactionRepository _transactionRepository;

  ReportViewModel({TransactionRepository? transactionRepository}) : _transactionRepository = transactionRepository ?? TransactionRepository();

  List<TransactionModel> transactions = [];
  bool isLoading = true;
  String? errorMessage;

  StreamSubscription<List<TransactionModel>>? _subscription;

  void init(String userId) {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    _subscription = _transactionRepository.transactionsStream(userId).listen((data) {
      transactions = data;
      isLoading = false;
      notifyListeners();
    }, onError: (_) {
      errorMessage = 'Gagal memuat laporan.';
      isLoading = false;
      notifyListeners();
    });
  }

   void initDummy() {
     transactions = [
       TransactionModel(id: 'tx1', type: 'income', amount: 2500000, category: 'Uang Saku', walletId: 'Dompet Utama', date: DateTime.now().subtract(const Duration(days: 1)), description: 'Transfer saku mingguan', createdAt: DateTime.now()),
       TransactionModel(id: 'tx2', type: 'expense', amount: 120000, category: 'Makanan', walletId: 'Dompet Utama', date: DateTime.now().subtract(const Duration(days: 2)), description: 'Makan siang kampus', createdAt: DateTime.now()),
       TransactionModel(id: 'tx3', type: 'expense', amount: 85000, category: 'Transport', walletId: 'Dompet Utama', date: DateTime.now().subtract(const Duration(days: 3)), description: 'Ojek online', createdAt: DateTime.now()),
       TransactionModel(id: 'tx4', type: 'income', amount: 500000, category: 'Beasiswa', walletId: 'Tabungan', date: DateTime.now().subtract(const Duration(days: 5)), description: 'Beasiswa bulan ini', createdAt: DateTime.now()),
       TransactionModel(id: 'tx5', type: 'expense', amount: 300000, category: 'Hiburan', walletId: 'Dompet Utama', date: DateTime.now().subtract(const Duration(days: 7)), description: 'Nonton bioskop', createdAt: DateTime.now()),
     ];
     isLoading = false;
     errorMessage = null;
     notifyListeners();
   }

   double get totalIncome => transactions.where((tx) => tx.type == 'income').fold(0, (sum, item) => sum + item.amount);
   double get totalExpense => transactions.where((tx) => tx.type == 'expense').fold(0, (sum, item) => sum + item.amount);
   double get balance => totalIncome - totalExpense;

   Map<String, double> get expenseByCategory {
     final result = <String, double>{};
     for (final tx in transactions.where((tx) => tx.type == 'expense')) {
       result[tx.category] = (result[tx.category] ?? 0) + tx.amount;
     }
     return result;
   }

   @override
   void dispose() {
     _subscription?.cancel();
     super.dispose();
   }
}
