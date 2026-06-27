import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../helpers/database_helper.dart';
import '../models/user_model.dart';
import 'budget_repository.dart';
import 'savings_repository.dart';
import 'wallet_repository.dart';

class AuthRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  // Load session dari SharedPreferences saat app start
  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUserId = prefs.getString('current_user_id');
    if (savedUserId != null) {
      final rows = await _db.query(
        'users',
        where: 'id = ?',
        whereArgs: [savedUserId],
      );
      if (rows.isNotEmpty) {
        _currentUser = UserModel.fromMap(rows.first);
      }
    }
  }

  Future<UserModel?> signInWithEmail(String email, String password) async {
    final rows = await _db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (rows.isEmpty) {
      throw Exception('Email atau password salah.');
    }
    _currentUser = UserModel.fromMap(rows.first);
    // Simpan session
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user_id', _currentUser!.id);
    return _currentUser;
  }

  Future<UserModel> registerWithEmail(
    String name,
    String email,
    String password,
  ) async {
    final existing = await _db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (existing.isNotEmpty) {
      throw Exception('Email sudah terdaftar.');
    }

    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final user = UserModel(
      id: id,
      name: name,
      email: email,
      password: password,
      photoUrl: null,
      createdAt: DateTime.now(),
    );
    await _db.insert('users', user.toMap());
    _currentUser = user;

    // Simpan session
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user_id', id);

    // Buat data default untuk user baru
    await WalletRepository().createDefaultWallets(id);
    await BudgetRepository().createDefaultBudgets(id);
    await SavingsRepository().createDefaultSavings(id);

    return user;
  }

  Future<void> signOut() async {
    _currentUser = null;
    // Hapus session
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user_id');
  }

  Future<void> resetPassword(String email) async {
    final rows = await _db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (rows.isEmpty) {
      throw Exception('Email tidak ditemukan.');
    }
    // Reset password tidak tersedia dalam mode lokal
    throw Exception(
      'Fitur reset password tidak tersedia. '
      'Hubungi administrator.',
    );
  }

  Future<void> signInWithGoogle() async {
    throw Exception('Login dengan Google tidak tersedia.');
  }

  Future<void> clearUserData(String userId) async {
    await _db.delete(
      'transactions',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    await _db.delete(
      'wallets',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    await _db.delete(
      'budgets',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    await _db.delete(
      'savings',
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }

  Future<void> updateUserName({
    required String userId,
    required String newName,
  }) async {
    await _db.update(
      'users',
      {'name': newName},
      where: 'id = ?',
      whereArgs: [userId],
    );
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(name: newName);
    }
  }

  Stream<UserModel?> userProfileStream(String userId) {
    final controller = StreamController<UserModel?>.broadcast();
    () async {
      final rows = await _db.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );
      controller.add(rows.isEmpty ? null : UserModel.fromMap(rows.first));
    }();
    return controller.stream;
  }

  Future<bool> getOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('hasSeenOnboarding') ?? false;
  }

  Future<void> setOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);
  }
}