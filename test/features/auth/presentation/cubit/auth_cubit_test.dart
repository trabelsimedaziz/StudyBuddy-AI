import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_out.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_state.dart';

class MockWatchAuthState extends Mock implements WatchAuthState {}

class MockSignOut extends Mock implements SignOut {}

void main() {
  late MockWatchAuthState watchAuthState;
  late MockSignOut signOut;
  late StreamController<AppUser?> users;

  const ana = AppUser(id: 'uid-1', email: 'ana@uni.edu', displayName: 'Ana');
  const signedIn = AuthState(status: AuthStatus.authenticated, user: ana);
  const signedOut = AuthState(status: AuthStatus.unauthenticated);

  setUp(() {
    watchAuthState = MockWatchAuthState();
    signOut = MockSignOut();
    users = StreamController<AppUser?>();
    when(() => watchAuthState()).thenAnswer((_) => users.stream);
  });

  tearDown(() => users.close());

  AuthCubit build() =>
      AuthCubit(watchAuthState: watchAuthState, signOut: signOut);

  test('starts in the unknown status', () {
    final cubit = build();

    expect(cubit.state, const AuthState());
    expect(cubit.state.status, AuthStatus.unknown);
    cubit.close();
  });

  blocTest<AuthCubit, AuthState>(
    'emits [authenticated, unauthenticated] as the auth stream changes',
    build: build,
    act: (_) {
      users
        ..add(ana)
        ..add(null);
    },
    expect: () => [signedIn, signedOut],
  );

  blocTest<AuthCubit, AuthState>(
    'signOut calls the use case and lets the stream report the change',
    build: build,
    setUp: () => when(() => signOut()).thenAnswer((_) async {}),
    act: (cubit) async {
      users.add(ana);
      await Future<void>.delayed(Duration.zero);
      await cubit.signOut();
      users.add(null);
    },
    expect: () => [signedIn, signedOut],
    verify: (_) => verify(() => signOut()).called(1),
  );

  blocTest<AuthCubit, AuthState>(
    'signOut emits the error message when it fails',
    build: build,
    setUp: () =>
        when(() => signOut())
            .thenThrow(const NetworkFailure('No connection. Try again.')),
    act: (cubit) async {
      users.add(ana);
      await Future<void>.delayed(Duration.zero);
      await cubit.signOut();
    },
    expect: () => [
      signedIn,
      signedIn.copyWith(errorMessage: 'No connection. Try again.'),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'userUpdated replaces the signed-in user',
    build: build,
    act: (cubit) async {
      users.add(ana);
      await Future<void>.delayed(Duration.zero);
      cubit.userUpdated(ana.copyWithName('Bea'));
    },
    expect: () => [
      signedIn,
      AuthState(
        status: AuthStatus.authenticated,
        user: ana.copyWithName('Bea'),
      ),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'userUpdated is ignored while signed out',
    build: build,
    act: (cubit) async {
      users.add(null);
      await Future<void>.delayed(Duration.zero);
      cubit.userUpdated(ana);
    },
    expect: () => [signedOut],
  );

  test('close cancels the auth stream subscription', () async {
    final cubit = build();
    expect(users.hasListener, isTrue);

    await cubit.close();

    expect(users.hasListener, isFalse);
  });
}

extension on AppUser {
  AppUser copyWithName(String name) =>
      AppUser(id: id, email: email, displayName: name);
}
