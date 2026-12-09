import '../../../../core/error/failure.dart';

/// User-facing messages from docs/specs/auth-profile.md (AC2, AC5, § 7).
abstract final class AuthErrorMessages {
  static const String emailInUse = 'This email is already used';
  static const String wrongCredentials = 'Wrong email or password';
  static const String noConnection = 'No connection. Try again.';
  static const String tooManyRequests = 'Too many attempts. Wait a moment.';
  static const String invalidEmail = 'Enter a valid email';
  static const String weakPassword = 'Password is too weak';
  static const String userDisabled = 'This account has been disabled';
  static const String requiresRecentLogin = 'Please sign in again';
  static const String notEnabled = 'Email sign-in is not enabled';
  static const String profileCreationFailed =
      'Could not create your profile. Try again.';
  static const String profileUpdateFailed =
      'Could not save your profile. Try again.';
  static const String signedOut = 'You are signed out';
  static const String unknown = 'Something went wrong. Try again.';
}

/// Maps a `FirebaseAuthException.code` to a [Failure]. Pure Dart, so it can be
/// tested without Firebase.
Failure mapAuthErrorCode(String code) {
  switch (code) {
    case 'network-request-failed':
      return const NetworkFailure(AuthErrorMessages.noConnection);
    case 'too-many-requests':
      return const AuthFailure(AuthErrorMessages.tooManyRequests);
    case 'email-already-in-use':
      return const AuthFailure(AuthErrorMessages.emailInUse);
    // Never reveal whether the email or the password was wrong (AC5).
    case 'wrong-password':
    case 'user-not-found':
    case 'invalid-credential':
    case 'invalid-login-credentials':
      return const AuthFailure(AuthErrorMessages.wrongCredentials);
    case 'invalid-email':
      return const AuthFailure(AuthErrorMessages.invalidEmail);
    case 'weak-password':
      return const AuthFailure(AuthErrorMessages.weakPassword);
    case 'user-disabled':
      return const AuthFailure(AuthErrorMessages.userDisabled);
    case 'requires-recent-login':
      return const AuthFailure(AuthErrorMessages.requiresRecentLogin);
    case 'operation-not-allowed':
      return const AuthFailure(AuthErrorMessages.notEnabled);
    default:
      return const AuthFailure(AuthErrorMessages.unknown);
  }
}

/// Maps a Firestore `FirebaseException.code` met while writing the profile.
Failure mapProfileErrorCode(String code, {required String fallbackMessage}) {
  switch (code) {
    case 'unavailable':
    case 'deadline-exceeded':
      return const NetworkFailure(AuthErrorMessages.noConnection);
    default:
      return AuthFailure(fallbackMessage);
  }
}
