import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late Register register;

  const user = AppUser(
    id: 'uid-2',
    email: 'new@example.com',
    displayName: 'Aziz',
  );

  setUp(() {
    repository = MockAuthRepository();
    register = Register(repository);
  });

  test('registers with trimmed name and normalised email when all fields are valid', () async {
    when(
      () => repository.register(
        displayName: any(named: 'displayName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => user);

    final result = await register(
      displayName: '  Aziz  ',
      email: ' New@Example.com ',
      password: 'secret123',
      confirmPassword: 'secret123',
    );

    expect(result, user);
    verify(
      () => repository.register(
        displayName: 'Aziz',
        email: 'new@example.com',
        password: 'secret123',
      ),
    ).called(1);
  });

  test('throws AuthFailure when the repository fails', () async {
    when(
      () => repository.register(
        displayName: any(named: 'displayName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('This email is already used'));

    await expectLater(
      register(
        displayName: 'Aziz',
        email: 'new@example.com',
        password: 'secret123',
        confirmPassword: 'secret123',
      ),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('throws ValidationFailure and skips the repository when passwords do not match', () async {
    await expectLater(
      register(
        displayName: 'Aziz',
        email: 'new@example.com',
        password: 'secret123',
        confirmPassword: 'different',
      ),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.register(
        displayName: any(named: 'displayName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });
}
