import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_routes.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_form_status.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/login_page.dart';

import '../auth_test_helpers.dart';

void main() {
  late MockLoginCubit loginCubit;
  late MockAuthCubit authCubit;

  setUp(() {
    loginCubit = MockLoginCubit();
    authCubit = MockAuthCubit();
    when(() => authCubit.state)
        .thenReturn(const AuthState(status: AuthStatus.unauthenticated));
    when(() => loginCubit.state).thenReturn(const LoginState());
    when(
      () => loginCubit.submit(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
    sl.registerFactory<LoginCubit>(() => loginCubit);
  });

  tearDown(() => sl.reset());

  Future<void> pumpLogin(WidgetTester tester) => pumpRoutedPage(
    tester,
    path: AppRoutes.login,
    page: const LoginPage(),
    authCubit: authCubit,
  );

  Finder signInButton() => find.widgetWithText(FilledButton, 'Sign in');

  testWidgets('shows a disabled button with a progress indicator while '
      'loading (AC6)', (tester) async {
    when(() => loginCubit.state)
        .thenReturn(const LoginState(status: AuthFormStatus.loading));

    await pumpRoutedPage(
      tester,
      path: AppRoutes.login,
      page: const LoginPage(),
      authCubit: authCubit,
      settle: false,
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('shows field errors and makes no call when the form is '
      'invalid (AC3)', (tester) async {
    await pumpLogin(tester);

    await tester.tap(signInButton());
    await tester.pump();

    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    verifyNever(
      () => loginCubit.submit(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('submits the entered credentials', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'ana@uni.edu',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret123',
    );
    await tester.tap(signInButton());
    await tester.pump();

    verify(() => loginCubit.submit(email: 'ana@uni.edu', password: 'secret123'))
        .called(1);
  });

  testWidgets('shows the error in a snackbar on failure (AC5)', (tester) async {
    whenListen(
      loginCubit,
      Stream.fromIterable(const [
        LoginState(status: AuthFormStatus.loading),
        LoginState(
          status: AuthFormStatus.failure,
          errorMessage: 'Wrong email or password',
        ),
      ]),
      initialState: const LoginState(),
    );

    await pumpLogin(tester);

    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text('Wrong email or password'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('toggles password visibility', (tester) async {
    await pumpLogin(tester);
    TextField passwordField() => tester.widget<TextField>(
      find.descendant(
        of: find.widgetWithText(TextFormField, 'Password'),
        matching: find.byType(TextField),
      ),
    );

    expect(passwordField().obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();

    expect(passwordField().obscureText, isFalse);
  });

  testWidgets('links to register and forgot password', (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text(stubRouteText(AppRoutes.forgotPassword)), findsOneWidget);
  });

  testWidgets('links to register', (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.text('No account? Create one'));
    await tester.pumpAndSettle();
    expect(find.text(stubRouteText(AppRoutes.register)), findsOneWidget);
  });
}
