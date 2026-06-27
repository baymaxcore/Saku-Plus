import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../models/wallet_model.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/wallet_repository.dart';

class TransactionViewModel extends ChangeNotifier {
  final TransactionRepository _transactionRepository;
  final WalletRepository _walletRepository;

  TransactionViewModel({
    TransactionRepository? transactionRepository,
    WalletRepository? walletRepository,
  })  : _transactionRepository = transactionRepository ?? TransactionRepository(),
        _walletRepository = walletRepository ?? WalletRepository();

  String transactionType = 'expense';
  double amount = 0;
  String category = 'Makanan';
  WalletModel? selectedWallet;
  DateTime selectedDate = DateTime.now();
  String description = '';
  String? message;
  bool isSaving = false;

  final expenseCategories = ['Makanan', 'Hiburan', 'Kuliah', 'Kost', 'Internet', 'Lain-lain'];
  final incomeCategories = ['Uang Saku', 'Side-job', 'Beasiswa', 'Hadiah', 'Lain-lain'];

  void updateType(String type) {
    transactionType = type;
    category = type == 'expense' ? expenseCategories.first : incomeCategories.first;
    notifyListeners();
  }

  void updateAmount(String value) {
    amount = double.tryParse(value.replaceAll('.', '').replaceAll('Rp', '').trim()) ?? 0;
    notifyListeners();
  }

  void selectCategory(String categoryValue) {
    category = categoryValue;
    notifyListeners();
  }

  void selectWallet(WalletModel? wallet) {
    selectedWallet = wallet;
    notifyListeners();
  }

  void selectDate(DateTime date) {
    selectedDate = date;
    notifyListeners();
  }

  void updateDescription(String text) {
    description = text;
    notifyListeners();
  }

  Future<bool> saveTransaction(String userId) async {
    if (selectedWallet == null || amount <= 0) {
      message = 'Pilih dompet dan masukkan jumlah yang valid.';
      notifyListeners();
      return false;
    }

    isSaving = true;
    message = null;
    notifyListeners();

    if (userId.isEmpty) {
      await Future.delayed(const Duration(milliseconds: 500));
      isSaving = false;
      message = 'Transaksi berhasil disimpan (dummy).';
      notifyListeners();
      return true;
    }

    try {
      final transaction = TransactionModel(
        id: '',
        type: transactionType,
        amount: amount,
        category: category,
        walletId: selectedWallet!.id,
        date: selectedDate,
        description: description,
        createdAt: DateTime.now(),
      );
      await _transactionRepository.createTransaction(userId, transaction);
      final newBalance = transactionType == 'income'
          ? selectedWallet!.balance + amount
          : selectedWallet!.balance - amount;
      await _walletRepository.updateWalletBalance(userId, selectedWallet!.id, newBalance);
      isSaving = false;
      message = 'Transaksi berhasil disimpan.';
      notifyListeners();
      return true;
    } catch (e) {
      isSaving = false;
      message = 'Gagal menyimpan transaksi.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTransaction(String userId, TransactionModel updated) async {
  isSaving = true;
  notifyListeners();
  try {
    await _transactionRepository.updateTransaction(userId, updated);
    isSaving = false;
    notifyListeners();
    return true;
  } catch (e) {
    isSaving = false;
    message = 'Gagal mengupdate transaksi.';
    notifyListeners();
    return false;
  }
}

Future<bool> deleteTransaction(String userId, String transactionId) async {
  try {
    await _transactionRepository.deleteTransaction(userId, transactionId);
    notifyListeners();
    return true;
  } catch (e) {
    message = 'Gagal menghapus transaksi.';
    notifyListeners();
    return false;
  }
}

  void reset() {
    transactionType = 'expense';
    amount = 0;
    category = expenseCategories.first;
    selectedWallet = null;
    selectedDate = DateTime.now();
    description = '';
    message = null;
    isSaving = false;
    notifyListeners();
  }
}
