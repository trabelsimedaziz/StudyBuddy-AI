import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/data/repositories/auth_error_mapper.dart';

void main() {
  group('mapAuthErrorCode', () {
    test('maps network-request-failed to NetworkFailure', () {
      final failure = mapAuthErrorCode('network-request-failed');

      expect(failure, isA<NetworkFailure>());
      expect(failure.message, 'No connection. Try again.');
    });

    const authCases = <String, String>{
      'too-many-requests': 'Too many attempts. Wait a moment.',
      'email-already-in-use': 'This email is already used',
      'wrong-password': 'Wrong email or password',
      'user-not-found': 'Wrong email or password',
      'invalid-credential': 'Wrong email or password',
      'invalid-login-credentials': 'Wrong email or password',
      'invalid-email': 'Enter a valid email',
      'weak-password': 'Password is too weak',
      'user-disabled': 'This account has been disabled',
      'requires-recent-login': 'Please sign in again',
      'operation-not-allowed': 'Email sign-in is not enabled',
      'some-new-code': 'Something went wrong. Try again.',
    };

    for (final entry in authCases.entries) {
      test('maps ${entry.key} to AuthFailure "${entry.value}"', () {
        final failure = mapAuthErrorCode(entry.key);

        expect(failure, isA<AuthFailure>());
        expect(failure.message, entry.value);
      });
    }
  });

  group('mapProfileErrorCode', () {
    for (final code in ['unavailable', 'deadline-exceeded']) {
      test('maps $code to NetworkFailure', () {
        final failure = mapProfileErrorCode(code, fallbackMessage: 'x');

        expect(failure, isA<NetworkFailure>());
        expect(failure.message, 'No connection. Try again.');
      });
    }

    test('maps any other code to AuthFailure with the fallback message', () {
      final failure = mapProfileErrorCode(
        'permission-denied',
        fallbackMessage: 'Could not save',
      );

      expect(failure, isA<AuthFailure>());
      expect(failure.message, 'Could not save');
    });
  });
}
