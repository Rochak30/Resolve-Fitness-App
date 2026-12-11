import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:resolve/repository/auth_repository.dart';

// Holds the auth state between the screens and the repository.
class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repository;

  AuthViewModel({required AuthRepository repository}) : _repository = repository;

  // ---------- State ----------
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get currentUserId => _repository.currentUserId;
  String? get currentUserEmail => _repository.currentUserEmail;
  bool get isLoggedIn => _repository.currentUserId != null;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ---------- Actions ----------
  /// Returns true if the sign in worked.
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.login(email, password);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _messageForAuthError(e, isLogin: true);
      return false;
    } catch (_) {
      _errorMessage = 'Sign in failed. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.register(name: name, email: email, password: password);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _messageForAuthError(e, isLogin: false);
      return false;
    } catch (_) {
      _errorMessage = 'Could not create account. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.logout();
      return true;
    } catch (_) {
      _errorMessage = 'Could not log out. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.sendPasswordReset(email);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _messageForAuthError(e, isLogin: true);
      return false;
    } catch (_) {
      _errorMessage = 'Could not send reset email. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _messageForAuthError(FirebaseAuthException e, {required bool isLogin}) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      default:
        return isLogin
            ? 'Sign in failed. Please try again.'
            : 'Could not create account. Please try again.';
    }
  }
}
