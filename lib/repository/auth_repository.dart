// Owner: Rochak

// What the app can ask for about signing in.
// Register and password screens can add their own methods here.
abstract class AuthRepository {
  /// Throws if the sign in fails.
  Future<void> login(String email, String password);
}
