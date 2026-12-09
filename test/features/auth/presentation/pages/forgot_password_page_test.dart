import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_routes.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_form_status.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/forgot_password_page.dart';

import '../auth_test_helpers.dart';

void main() {
  late MockForgotPasswordCubit cubit;
  late MockAuthCubit authCubit;

  setUp(() {
    cubit = MockForgotPasswordCubit();
    authCubit = MockAuthCubit();
    when(() => authCubit.state)
        .thenReturn(const AuthState(status: AuthStatus.unauthenticated));
    when(() => cubit.state).thenReturn(const ForgotPasswordState());
    when(() => cubit.submit(any())).thenAnswer((_) async {});
    sl.registerFactory<ForgotPasswordCubit>(() => cubit);
  });

  tearDown(() => sl.reset());

  Future<void> pumpPage(WidgetTester tester) => pumpRoutedPage(
    tester,
    path: AppRoutes.forgotPassword,
    page: const ForgotPasswordPage(),
    authCubit: authCubit,
  );

  testWidgets('shows a field error and makes no call for a bad email', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.enterText(find.byType(TextFormField), 'not-an-email');
    await tester.tap(find.text('Send link'));
    await tester.pump();

    expect(find.text('Enter a valid email'), findsOneWidget);
    verifyNever(() => cubit.submit(any()));
  });

  testWidgets('submits a valid email', (tester) async {
    await pumpPage(tester);

    await tester.enterText(find.byType(TextFormField), 'ana@uni.edu');
    await tester.tap(find.text('Send link'));
    await tester.pump();

    verify(() => cubit.submit('ana@uni.edu')).called(1);
  });

  testWidgets('shows a progress indicator while loading', (tester) async {
    when(() => cubit.state)
        .thenReturn(const ForgotPasswordState(status: AuthFormStatus.loading));

    await pumpRoutedPage(
      tester,
      path: AppRoutes.forgotPassword,
      page: const ForgotPasswordPage(),
      authCubit: authCubit,
      settle: false,
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the neutral "sent" message on success (AC9)', (
    tester,
  ) async {
    when(() => cubit.state)
        .thenReturn(const ForgotPasswordState(status: AuthFormStatus.success));

    await pumpPage(tester);

    expect(
      find.text('If an account exists, a reset email was sent'),
      findsOneWidget,
    );
  });

  testWidgets('shows the error in a snackbar on failure', (tester) async {
    whenListen(
      cubit,
      Stream.fromIterable(const [
        ForgotPasswordState(status: AuthFormStatus.loading),
        ForgotPasswordState(
          status: AuthFormStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ]),
      initialState: const ForgotPasswordState(),
    );

    await pumpPage(tester);

    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text('No connection. Try again.'),
      ),
      findsOneWidget,
    );
  });
}
