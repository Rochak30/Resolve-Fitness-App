// Owner: Rochak

import 'package:flutter/foundation.dart';
import 'package:resolve/repository/auth_repository.dart';

// Holds the sign in state between the screens and the repository.
class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repository;

  AuthViewModel({required AuthRepository repository})
    : _repository = repository;

  // ---------- State ----------
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ---------- Actions ----------
  /// Returns true if the sign in worked.
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.login(email, password);
      return true;
    } catch (e) {
      _errorMessage = 'Sign in failed. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
