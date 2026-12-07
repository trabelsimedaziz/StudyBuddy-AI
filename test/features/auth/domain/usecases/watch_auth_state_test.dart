import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late WatchAuthState watchAuthState;

  const user = AppUser(
    id: 'uid-1',
    email: 'aziz@example.com',
    displayName: 'Aziz',
  );

  setUp(() {
    repository = MockAuthRepository();
    watchAuthState = WatchAuthState(repository);
  });

  test('emits null when signed out and then the user when signed in', () {
    when(() => repository.authStateChanges())
        .thenAnswer((_) => Stream.fromIterable([null, user]));

    expect(watchAuthState(), emitsInOrder([null, user]));
  });

  test('forwards a stream error from the repository', () {
    when(() => repository.authStateChanges())
        .thenAnswer((_) => Stream.error(StateError('offline')));

    expect(watchAuthState(), emitsError(isA<StateError>()));
  });
}
