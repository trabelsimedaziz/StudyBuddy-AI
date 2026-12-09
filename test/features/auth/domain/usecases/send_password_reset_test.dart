import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SendPasswordReset sendPasswordReset;

  setUp(() {
    repository = MockAuthRepository();
    sendPasswordReset = SendPasswordReset(repository);
  });

  test('sends the reset with a normalised email', () async {
    when(() => repository.sendPasswordReset(any())).thenAnswer((_) async {});

    await sendPasswordReset(' Aziz@Example.com ');

    verify(() => repository.sendPasswordReset('aziz@example.com')).called(1);
  });

  test('throws NetworkFailure when the repository fails', () async {
    when(() => repository.sendPasswordReset(any()))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      sendPasswordReset('aziz@example.com'),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test(
    'throws ValidationFailure and skips the repository for an invalid email',
    () async {
      await expectLater(
        sendPasswordReset('not-an-email'),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(() => repository.sendPasswordReset(any()));
    },
  );
}
