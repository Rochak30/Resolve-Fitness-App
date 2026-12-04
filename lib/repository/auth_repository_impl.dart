// Owner: Rochak

import 'package:resolve/repository/auth_repository.dart';

// Sprint 1 only pretends to sign in: there is no account check yet, so any
// email and passkey that pass the form's checks are accepted.
class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<void> login(String email, String password) async {
    // Firebase sign in will go here in a later sprint.
  }
}
