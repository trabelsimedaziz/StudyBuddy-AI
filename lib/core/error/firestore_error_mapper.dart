import 'failure.dart';

/// User-facing messages for Firestore errors shared by every feature.
abstract final class FirestoreErrorMessages {
  static const String noConnection = 'No connection. Try again.';
  static const String signedOut = 'You are signed out';
  static const String noAccess = 'You do not have access to this data';
  static const String unknown = 'Something went wrong. Try again.';
}

/// Maps a Firestore `FirebaseException.code` to a [Failure]. Pure Dart, so
/// it can be tested without Firebase.
Failure mapFirestoreErrorCode(
  String code, {
  String notFoundMessage = FirestoreErrorMessages.unknown,
}) {
  switch (code) {
    case 'unavailable':
    case 'deadline-exceeded':
      return const NetworkFailure(FirestoreErrorMessages.noConnection);
    case 'unauthenticated':
      return const AuthFailure(FirestoreErrorMessages.signedOut);
    case 'permission-denied':
      return const AuthFailure(FirestoreErrorMessages.noAccess);
    case 'not-found':
      return NotFoundFailure(notFoundMessage);
    default:
      return const NetworkFailure(FirestoreErrorMessages.unknown);
  }
}
