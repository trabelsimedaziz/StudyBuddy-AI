import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_form_status.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';

class MockSendPasswordReset extends Mock implements SendPasswordReset {}

void main() {
  late MockSendPasswordReset sendPasswordReset;

  setUp(() => sendPasswordReset = MockSendPasswordReset());

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, success] when the reset email is requested',
    build: () => ForgotPasswordCubit(sendPasswordReset: sendPasswordReset),
    setUp: () => when(() => sendPasswordReset(any())).thenAnswer((_) async {}),
    act: (cubit) => cubit.submit('ana@uni.edu'),
    expect: () => const [
      ForgotPasswordState(status: AuthFormStatus.loading),
      ForgotPasswordState(status: AuthFormStatus.success),
    ],
    verify: (_) => verify(() => sendPasswordReset('ana@uni.edu')).called(1),
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, failure] on too many requests',
    build: () => ForgotPasswordCubit(sendPasswordReset: sendPasswordReset),
    setUp: () =>
        when(() => sendPasswordReset(any()))
            .thenThrow(const AuthFailure('Too many attempts. Wait a moment.')),
    act: (cubit) => cubit.submit('ana@uni.edu'),
    expect: () => const [
      ForgotPasswordState(status: AuthFormStatus.loading),
      ForgotPasswordState(
        status: AuthFormStatus.failure,
        errorMessage: 'Too many attempts. Wait a moment.',
      ),
    ],
  );
}
