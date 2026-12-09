import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignIn signIn;

  const user = AppUser(
    id: 'uid-1',
    email: 'aziz@example.com',
    displayName: 'Aziz',
  );

  setUp(() {
    repository = MockAuthRepository();
    signIn = SignIn(repository);
  });

  test(
    'returns the user and passes the normalised email when sign-in succeeds',
    () async {
      when(
        () => repository.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => user);

      final result = await signIn(
        email: ' Aziz@Example.com ',
        password: 'secret123',
      );

      expect(result, user);
      verify(
        () =>
            repository.signIn(email: 'aziz@example.com', password: 'secret123'),
      ).called(1);
    },
  );

  test(
    'throws AuthFailure when the repository rejects the credentials',
    () async {
      when(
        () => repository.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const AuthFailure('Wrong email or password'));

      await expectLater(
        signIn(email: 'aziz@example.com', password: 'wrong'),
        throwsA(isA<AuthFailure>()),
      );
    },
  );

  test('throws ValidationFailure and skips the repository when the email is invalid', () async {
    await expectLater(
      signIn(email: 'not-an-email', password: 'secret123'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });
}
