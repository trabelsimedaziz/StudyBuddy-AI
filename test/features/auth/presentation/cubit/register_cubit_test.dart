import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_form_status.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';

class MockRegister extends Mock implements Register {}

void main() {
  late MockRegister register;

  const ana = AppUser(id: 'uid-1', email: 'ana@uni.edu', displayName: 'Ana');

  setUp(() => register = MockRegister());

  When<Future<AppUser>> stubRegister() => when(
    () => register(
      displayName: any(named: 'displayName'),
      email: any(named: 'email'),
      password: any(named: 'password'),
      confirmPassword: any(named: 'confirmPassword'),
    ),
  );

  Future<void> submit(RegisterCubit cubit) => cubit.submit(
    displayName: 'Ana',
    email: 'ana@uni.edu',
    password: 'secret123',
    confirmPassword: 'secret123',
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, success] with the created user',
    build: () => RegisterCubit(register: register),
    setUp: () => stubRegister().thenAnswer((_) async => ana),
    act: submit,
    expect: () => const [
      RegisterState(status: AuthFormStatus.loading),
      RegisterState(status: AuthFormStatus.success, user: ana),
    ],
    verify: (_) => verify(
      () => register(
        displayName: 'Ana',
        email: 'ana@uni.edu',
        password: 'secret123',
        confirmPassword: 'secret123',
      ),
    ).called(1),
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, failure] when the email is already used',
    build: () => RegisterCubit(register: register),
    setUp: () => stubRegister().thenThrow(
      const AuthFailure('This email is already used'),
    ),
    act: submit,
    expect: () => const [
      RegisterState(status: AuthFormStatus.loading),
      RegisterState(
        status: AuthFormStatus.failure,
        errorMessage: 'This email is already used',
      ),
    ],
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, failure] when the profile could not be created',
    build: () => RegisterCubit(register: register),
    setUp: () => stubRegister().thenThrow(
      const AuthFailure('Could not create your profile. Try again.'),
    ),
    act: submit,
    expect: () => const [
      RegisterState(status: AuthFormStatus.loading),
      RegisterState(
        status: AuthFormStatus.failure,
        errorMessage: 'Could not create your profile. Try again.',
      ),
    ],
  );
}
