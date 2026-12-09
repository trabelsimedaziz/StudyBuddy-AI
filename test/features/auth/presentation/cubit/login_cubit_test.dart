import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_form_status.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';

class MockSignIn extends Mock implements SignIn {}

void main() {
  late MockSignIn signIn;

  const ana = AppUser(id: 'uid-1', email: 'ana@uni.edu', displayName: 'Ana');

  setUp(() => signIn = MockSignIn());

  When<Future<AppUser>> stubSignIn() => when(
    () => signIn(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, success] when sign-in succeeds',
    build: () => LoginCubit(signIn: signIn),
    setUp: () => stubSignIn().thenAnswer((_) async => ana),
    act: (cubit) => cubit.submit(email: 'ana@uni.edu', password: 'secret123'),
    expect: () => const [
      LoginState(status: AuthFormStatus.loading),
      LoginState(status: AuthFormStatus.success),
    ],
    verify: (_) =>
        verify(() => signIn(email: 'ana@uni.edu', password: 'secret123'))
            .called(1),
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, failure] with the message when credentials are wrong',
    build: () => LoginCubit(signIn: signIn),
    setUp: () =>
        stubSignIn().thenThrow(const AuthFailure('Wrong email or password')),
    act: (cubit) => cubit.submit(email: 'ana@uni.edu', password: 'bad-pass'),
    expect: () => const [
      LoginState(status: AuthFormStatus.loading),
      LoginState(
        status: AuthFormStatus.failure,
        errorMessage: 'Wrong email or password',
      ),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, failure] when there is no network',
    build: () => LoginCubit(signIn: signIn),
    setUp: () => stubSignIn().thenThrow(
      const NetworkFailure('No connection. Try again.'),
    ),
    act: (cubit) => cubit.submit(email: 'ana@uni.edu', password: 'secret123'),
    expect: () => const [
      LoginState(status: AuthFormStatus.loading),
      LoginState(
        status: AuthFormStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'ignores a second submit while one is loading',
    build: () => LoginCubit(signIn: signIn),
    setUp: () => stubSignIn().thenAnswer((_) async => ana),
    act: (cubit) {
      cubit
        ..submit(email: 'ana@uni.edu', password: 'secret123')
        ..submit(email: 'ana@uni.edu', password: 'secret123');
    },
    expect: () => const [
      LoginState(status: AuthFormStatus.loading),
      LoginState(status: AuthFormStatus.success),
    ],
    verify: (_) => verify(
      () => signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).called(1),
  );
}
