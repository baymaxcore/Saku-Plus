import 'dart:async';
import 'package:flutter/material.dart';
import '../models/budget_model.dart';
import '../models/savings_model.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import '../models/wallet_model.dart';
import '../repositories/budget_repository.dart';
import '../repositories/savings_repository.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/wallet_repository.dart';

class HomeViewModel extends ChangeNotifier {
  final WalletRepository _walletRepository;
  final TransactionRepository _transactionRepository;
  final BudgetRepository _budgetRepository;
  final SavingsRepository _savingsRepository;

  HomeViewModel({
    WalletRepository? walletRepository,
    TransactionRepository? transactionRepository,
    BudgetRepository? budgetRepository,
    SavingsRepository? savingsRepository,
  })  : _walletRepository = walletRepository ?? WalletRepository(),
        _transactionRepository = transactionRepository ?? TransactionRepository(),
        _budgetRepository = budgetRepository ?? BudgetRepository(),
        _savingsRepository = savingsRepository ?? SavingsRepository();

  UserModel? user;
  List<WalletModel> wallets = [];
  List<TransactionModel> transactions = [];
  List<BudgetModel> budgets = [];
  List<SavingsModel> savings = [];
  bool isLoading = true;
  String? errorMessage;

  StreamSubscription<List<WalletModel>>? _walletSubscription;
  StreamSubscription<List<TransactionModel>>? _transactionSubscription;
  StreamSubscription<List<BudgetModel>>? _budgetSubscription;
  StreamSubscription<List<SavingsModel>>? _savingsSubscription;

  void init(String userId) {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    _walletSubscription = _walletRepository.walletsStream(userId).listen((walletsData) {
      wallets = walletsData;
      notifyListeners();
    }, onError: (error) {
      errorMessage = 'Gagal memuat dompet.';
      notifyListeners();
    });

    _transactionSubscription = _transactionRepository.transactionsStream(userId).listen((transactionData) {
      transactions = transactionData;
      notifyListeners();
    }, onError: (error) {
      errorMessage = 'Gagal memuat transaksi.';
      notifyListeners();
    });

    _budgetSubscription = _budgetRepository.budgetsStream(userId).listen((budgetData) {
      budgets = budgetData;
      notifyListeners();
    }, onError: (error) {
      errorMessage = 'Gagal memuat budget.';
      notifyListeners();
    });

    _savingsSubscription = _savingsRepository.savingsStream(userId).listen((savingsData) {
      savings = savingsData;
      notifyListeners();
    }, onError: (error) {
      errorMessage = 'Gagal memuat target tabungan.';
      notifyListeners();
    });

    isLoading = false;
    notifyListeners();
  }

  void initDummy() {
    isLoading = false;
    errorMessage = null;
    wallets = [
      WalletModel(id: 'wallet_1', name: 'Dompet Utama', type: 'cash', balance: 4800000, createdAt: DateTime.now()),
      WalletModel(id: 'wallet_2', name: 'Tabungan', type: 'saving', balance: 2500000, createdAt: DateTime.now()),
      WalletModel(id: 'wallet_3', name: 'Investasi', type: 'investment', balance: 1200000, createdAt: DateTime.now()),
    ];
    transactions = [
      TransactionModel(id: 'tx1', type: 'income', amount: 2500000, category: 'Uang Saku', walletId: 'Dompet Utama', date: DateTime.now().subtract(const Duration(days: 1)), description: 'Transfer saku mingguan', createdAt: DateTime.now()),
      TransactionModel(id: 'tx2', type: 'expense', amount: 120000, category: 'Makanan', walletId: 'Dompet Utama', date: DateTime.now().subtract(const Duration(days: 2)), description: 'Makan siang kampus', createdAt: DateTime.now()),
      TransactionModel(id: 'tx3', type: 'expense', amount: 85000, category: 'Transport', walletId: 'Dompet Utama', date: DateTime.now().subtract(const Duration(days: 3)), description: 'Ojek online', createdAt: DateTime.now()),
      TransactionModel(id: 'tx4', type: 'income', amount: 500000, category: 'Beasiswa', walletId: 'Tabungan', date: DateTime.now().subtract(const Duration(days: 5)), description: 'Beasiswa bulan ini', createdAt: DateTime.now()),
      TransactionModel(id: 'tx5', type: 'expense', amount: 300000, category: 'Hiburan', walletId: 'Dompet Utama', date: DateTime.now().subtract(const Duration(days: 7)), description: 'Nonton bioskop', createdAt: DateTime.now()),
    ];
    budgets = [
      BudgetModel(id: 'budget_1', category: 'Makanan', allocated: 800000, createdAt: DateTime.now()),
      BudgetModel(id: 'budget_2', category: 'Transport', allocated: 500000, createdAt: DateTime.now()),
      BudgetModel(id: 'budget_3', category: 'Hiburan', allocated: 400000, createdAt: DateTime.now()),
    ];
    savings = [
      SavingsModel(id: 'saving_1', name: 'Dana Darurat', targetAmount: 2000000, currentAmount: 950000, createdAt: DateTime.now()),
      SavingsModel(id: 'saving_2', name: 'Liburan', targetAmount: 1500000, currentAmount: 620000, createdAt: DateTime.now()),
    ];
    notifyListeners();
  }

  void updateUser(UserModel newUser) {
    user = newUser;
    notifyListeners();
  }

  double get totalBalance => wallets.fold<double>(0, (sum, wallet) => sum + wallet.balance);

  double get totalIncomeThisMonth {
    final now = DateTime.now();
    return transactions
        .where((tx) => tx.type == 'income' && tx.date.year == now.year && tx.date.month == now.month)
        .fold<double>(0, (sum, tx) => sum + tx.amount);
  }

  double get totalExpenseThisMonth {
    final now = DateTime.now();
    return transactions
        .where((tx) => tx.type == 'expense' && tx.date.year == now.year && tx.date.month == now.month)
        .fold<double>(0, (sum, tx) => sum + tx.amount);
  }

  double get budgetProgressPercent {
    if (budgets.isEmpty) return 0;
    final totalAllocated = budgets.fold<double>(0, (sum, item) => sum + item.allocated);
    final totalSpent = totalExpenseThisMonth;
    return totalAllocated <= 0 ? 0 : (totalSpent / totalAllocated).clamp(0, 1);
  }

  double get savingsProgressPercent {
    if (savings.isEmpty) return 0;
    final totalTarget = savings.fold<double>(0, (sum, item) => sum + item.targetAmount);
    final totalCurrent = savings.fold<double>(0, (sum, item) => sum + item.currentAmount);
    return totalTarget <= 0 ? 0 : (totalCurrent / totalTarget).clamp(0, 1);
  }

  List<TransactionModel> get recentTransactions => transactions.take(5).toList();

  Future<void> addWallet(String userId, WalletModel wallet) async {
    if (userId.isEmpty) {
      wallets.add(wallet.id.isEmpty
          ? WalletModel(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              name: wallet.name,
              type: wallet.type,
              balance: wallet.balance,
              createdAt: wallet.createdAt,
            )
          : wallet);
      notifyListeners();
      return;
    }
    try {
      await _walletRepository.createWallet(userId, wallet);
    } catch (e) {
      errorMessage = 'Gagal menambahkan dompet baru.';
      notifyListeners();
    }
  }

  Future<void> updateWallet(String userId, WalletModel wallet) async {
    if (userId.isEmpty) {
      final index = wallets.indexWhere((item) => item.id == wallet.id);
      if (index >= 0) {
        wallets[index] = wallet;
        notifyListeners();
      }
      return;
    }
    try {
      await _walletRepository.updateWallet(userId, wallet);
    } catch (e) {
      errorMessage = 'Gagal memperbarui dompet.';
      notifyListeners();
    }
  }

  Future<void> deleteWallet(String userId, String walletId) async {
    if (userId.isEmpty) {
      wallets.removeWhere((item) => item.id == walletId);
      notifyListeners();
      return;
    }
    try {
      await _walletRepository.deleteWallet(userId, walletId);
    } catch (e) {
      errorMessage = 'Gagal menghapus dompet.';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _walletSubscription?.cancel();
    _transactionSubscription?.cancel();
    _budgetSubscription?.cancel();
    _savingsSubscription?.cancel();
    super.dispose();
  }
}
