import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_out.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignOut signOut;

  setUp(() {
    repository = MockAuthRepository();
    signOut = SignOut(repository);
  });

  test('signs out through the repository', () async {
    when(() => repository.signOut()).thenAnswer((_) async {});

    await signOut();

    verify(() => repository.signOut()).called(1);
  });

  test(
    'throws NetworkFailure when the repository cannot reach the server',
    () async {
      // The repository fails asynchronously (a rejected Future), like the
      // real Firebase call. `thenThrow` would throw synchronously instead.
      when(() => repository.signOut()).thenAnswer(
        (_) async => throw const NetworkFailure('No connection. Try again.'),
      );

      await expectLater(() => signOut(), throwsA(isA<NetworkFailure>()));
    },
  );
}
