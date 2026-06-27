import 'dart:async';
import 'package:flutter/material.dart';
import '../models/budget_model.dart';
import '../models/savings_model.dart';
import '../repositories/budget_repository.dart';
import '../repositories/savings_repository.dart';

class ProfileViewModel extends ChangeNotifier {
  final BudgetRepository _budgetRepository;
  final SavingsRepository _savingsRepository;

  ProfileViewModel({
    BudgetRepository? budgetRepository,
    SavingsRepository? savingsRepository,
  })  : _budgetRepository = budgetRepository ?? BudgetRepository(),
        _savingsRepository = savingsRepository ?? SavingsRepository();

  List<BudgetModel> budgets = [];
  List<SavingsModel> savings = [];
  bool notificationsEnabled = true;
  String? errorMessage;

  StreamSubscription<List<BudgetModel>>? _budgetSubscription;
  StreamSubscription<List<SavingsModel>>? _savingsSubscription;

  void init(String userId) {
    _budgetSubscription = _budgetRepository.budgetsStream(userId).listen((data) {
      budgets = data;
      notifyListeners();
    }, onError: (_) {
      errorMessage = 'Gagal memuat budget.';
      notifyListeners();
    });

    _savingsSubscription = _savingsRepository.savingsStream(userId).listen((data) {
      savings = data;
      notifyListeners();
    }, onError: (_) {
      errorMessage = 'Gagal memuat target tabungan.';
      notifyListeners();
    });
  }

  void initDummy() {
    budgets = [
      BudgetModel(id: 'budget_1', category: 'Makanan', allocated: 800000, createdAt: DateTime.now()),
      BudgetModel(id: 'budget_2', category: 'Transport', allocated: 500000, createdAt: DateTime.now()),
      BudgetModel(id: 'budget_3', category: 'Hiburan', allocated: 400000, createdAt: DateTime.now()),
    ];
    savings = [
      SavingsModel(id: 'saving_1', name: 'Dana Darurat', targetAmount: 2000000, currentAmount: 950000, createdAt: DateTime.now()),
      SavingsModel(id: 'saving_2', name: 'Liburan', targetAmount: 1500000, currentAmount: 620000, createdAt: DateTime.now()),
    ];
    notificationsEnabled = true;
    errorMessage = null;
    notifyListeners();
  }

  void toggleNotifications() {
    notificationsEnabled = !notificationsEnabled;
    notifyListeners();
  }

  Future<void> addBudget(String userId, BudgetModel budget) async {
    if (userId.isEmpty) {
      budgets.add(budget.id.isEmpty
          ? BudgetModel(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              category: budget.category,
              allocated: budget.allocated,
              createdAt: budget.createdAt,
            )
          : budget);
      notifyListeners();
      return;
    }
    try {
      await _budgetRepository.createBudget(userId, budget);
    } catch (e) {
      errorMessage = 'Gagal menambahkan budget.';
      notifyListeners();
    }
  }

  Future<void> updateBudget(String userId, BudgetModel budget) async {
    if (userId.isEmpty) {
      final index = budgets.indexWhere((item) => item.id == budget.id);
      if (index >= 0) {
        budgets[index] = budget;
        notifyListeners();
      }
      return;
    }
    try {
      await _budgetRepository.updateBudget(userId, budget);
    } catch (e) {
      errorMessage = 'Gagal memperbarui budget.';
      notifyListeners();
    }
  }

  Future<void> deleteBudget(String userId, String budgetId) async {
    if (userId.isEmpty) {
      budgets.removeWhere((item) => item.id == budgetId);
      notifyListeners();
      return;
    }
    try {
      await _budgetRepository.deleteBudget(userId, budgetId);
    } catch (e) {
      errorMessage = 'Gagal menghapus budget.';
      notifyListeners();
    }
  }

  Future<void> addSavings(String userId, SavingsModel savingsGoal) async {
    if (userId.isEmpty) {
      savings.add(savingsGoal.id.isEmpty
          ? SavingsModel(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              name: savingsGoal.name,
              targetAmount: savingsGoal.targetAmount,
              currentAmount: savingsGoal.currentAmount,
              createdAt: savingsGoal.createdAt,
            )
          : savingsGoal);
      notifyListeners();
      return;
    }
    try {
      await _savingsRepository.createSavingsGoal(userId, savingsGoal);
    } catch (e) {
      errorMessage = 'Gagal menambahkan target tabungan.';
      notifyListeners();
    }
  }

  Future<void> updateSavings(String userId, SavingsModel savingsGoal) async {
    if (userId.isEmpty) {
      final index = savings.indexWhere((item) => item.id == savingsGoal.id);
      if (index >= 0) {
        savings[index] = savingsGoal;
        notifyListeners();
      }
      return;
    }
    try {
      await _savingsRepository.updateSavingsGoal(userId, savingsGoal);
    } catch (e) {
      errorMessage = 'Gagal memperbarui target tabungan.';
      notifyListeners();
    }
  }

  Future<void> deleteSavings(String userId, String savingId) async {
    if (userId.isEmpty) {
      savings.removeWhere((item) => item.id == savingId);
      notifyListeners();
      return;
    }
    try {
      await _savingsRepository.deleteSavingsGoal(userId, savingId);
    } catch (e) {
      errorMessage = 'Gagal menghapus target tabungan.';
      notifyListeners();
    }
  }

  double budgetUsed(String category) {
    final budget = budgets.firstWhere((item) => item.category == category, orElse: () => BudgetModel(id: '', category: category, allocated: 0, createdAt: DateTime.now()));
    final spent = 0.0;
    if (budget.allocated <= 0) return 0;
    return (spent / budget.allocated).clamp(0, 1);
  }

  @override
  void dispose() {
    _budgetSubscription?.cancel();
    _savingsSubscription?.cancel();
    super.dispose();
  }
}
