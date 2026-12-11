abstract class AuthRepository {
  Future<void> login(String email, String password);
  Future<void> register({
    required String name,
    required String email,
    required String password,
  });
  Future<void> logout();
  Future<void> sendPasswordReset(String email);
  String? get currentUserId;
  String? get currentUserEmail;
}
