import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/core/error/firestore_error_mapper.dart';

void main() {
  for (final code in ['unavailable', 'deadline-exceeded']) {
    test('maps $code to NetworkFailure "No connection"', () {
      final failure = mapFirestoreErrorCode(code);

      expect(failure, isA<NetworkFailure>());
      expect(failure.message, 'No connection. Try again.');
    });
  }

  test('maps unauthenticated to AuthFailure "You are signed out"', () {
    final failure = mapFirestoreErrorCode('unauthenticated');

    expect(failure, isA<AuthFailure>());
    expect(failure.message, 'You are signed out');
  });

  test('maps permission-denied to AuthFailure', () {
    final failure = mapFirestoreErrorCode('permission-denied');

    expect(failure, isA<AuthFailure>());
    expect(failure.message, 'You do not have access to this data');
  });

  test('maps not-found to NotFoundFailure with the given message', () {
    final failure = mapFirestoreErrorCode(
      'not-found',
      notFoundMessage: 'This note was deleted',
    );

    expect(failure, isA<NotFoundFailure>());
    expect(failure.message, 'This note was deleted');
  });

  test('maps an unknown code to a generic failure', () {
    final failure = mapFirestoreErrorCode('internal');

    expect(failure.message, 'Something went wrong. Try again.');
  });
}
