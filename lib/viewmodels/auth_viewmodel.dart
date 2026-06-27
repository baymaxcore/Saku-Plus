import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;

  AuthViewModel({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository();

  bool isLoading = false;
  String? errorMessage;

  // Tambahkan ini — load session saat app start
  Future<void> loadSession() async {
    await _authRepository.loadSession();
    notifyListeners();
  }

  Future<void> loginWithEmail({
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _authRepository.signInWithEmail(email, password);
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _authRepository.registerWithEmail(name, email, password);
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loginWithGoogle() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _authRepository.signInWithGoogle();
    } catch (e) {
      errorMessage = 'Login Google tidak tersedia.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resetPassword(String email) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _authRepository.resetPassword(email);
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authRepository.signOut();
    notifyListeners();
  }

  Future<void> clearUserData(String userId) async {
    await _authRepository.clearUserData(userId);
  }

  Future<void> updateUserName({
    required String userId,
    required String newName,
  }) async {
    await _authRepository.updateUserName(
      userId: userId,
      newName: newName,
    );
    notifyListeners();
  }

  UserModel? get currentUser => _authRepository.currentUser;

  Future<bool> getOnboardingSeen() async {
    return await _authRepository.getOnboardingSeen();
  }

  Future<void> setOnboardingSeen() async {
    await _authRepository.setOnboardingSeen();
  }
}