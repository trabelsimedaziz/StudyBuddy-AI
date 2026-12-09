import '../entities/app_user.dart';

/// Contract for authentication and the signed-in user's profile.
/// Implementations live in data/ and throw a Failure on error.
abstract interface class AuthRepository {
  /// Emits the signed-in user, or null when signed out.
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<AppUser> signIn({required String email, required String password});

  Future<AppUser> register({
    required String displayName,
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> sendPasswordReset(String email);

  Future<void> updateDisplayName(String displayName);
}
