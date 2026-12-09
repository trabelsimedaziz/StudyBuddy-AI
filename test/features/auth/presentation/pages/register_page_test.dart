import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_routes.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_form_status.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/register_page.dart';

import '../auth_test_helpers.dart';

void main() {
  late MockRegisterCubit registerCubit;
  late MockAuthCubit authCubit;

  const ana = AppUser(id: 'uid-1', email: 'ana@uni.edu', displayName: 'Ana');

  setUpAll(() => registerFallbackValue(ana));

  setUp(() {
    registerCubit = MockRegisterCubit();
    authCubit = MockAuthCubit();
    when(() => authCubit.state)
        .thenReturn(const AuthState(status: AuthStatus.unauthenticated));
    when(() => registerCubit.state).thenReturn(const RegisterState());
    when(
      () => registerCubit.submit(
        displayName: any(named: 'displayName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        confirmPassword: any(named: 'confirmPassword'),
      ),
    ).thenAnswer((_) async {});
    sl.registerFactory<RegisterCubit>(() => registerCubit);
  });

  tearDown(() => sl.reset());

  Future<void> pumpRegister(WidgetTester tester) => pumpRoutedPage(
    tester,
    path: AppRoutes.register,
    page: const RegisterPage(),
    authCubit: authCubit,
  );

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Finder createButton() => find.widgetWithText(FilledButton, 'Create account');

  testWidgets('shows every field error and makes no call (AC3)', (
    tester,
  ) async {
    await pumpRegister(tester);

    await tester.enterText(field('Password'), 'short');
    await tester.enterText(field('Confirm password'), 'other');
    await tester.tap(createButton());
    await tester.pump();

    expect(find.text('Name must be 2 to 40 characters'), findsOneWidget);
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Password must be at least 8 characters'), findsOneWidget);
    expect(find.text('Passwords do not match'), findsOneWidget);
    verifyNever(
      () => registerCubit.submit(
        displayName: any(named: 'displayName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        confirmPassword: any(named: 'confirmPassword'),
      ),
    );
  });

  testWidgets('submits a valid form', (tester) async {
    await pumpRegister(tester);

    await tester.enterText(field('Name'), 'Ana');
    await tester.enterText(field('Email'), 'ana@uni.edu');
    await tester.enterText(field('Password'), 'secret123');
    await tester.enterText(field('Confirm password'), 'secret123');
    await tester.ensureVisible(createButton());
    await tester.tap(createButton());
    await tester.pump();

    verify(
      () => registerCubit.submit(
        displayName: 'Ana',
        email: 'ana@uni.edu',
        password: 'secret123',
        confirmPassword: 'secret123',
      ),
    ).called(1);
  });

  testWidgets('shows a progress indicator while loading', (tester) async {
    when(() => registerCubit.state)
        .thenReturn(const RegisterState(status: AuthFormStatus.loading));

    await pumpRoutedPage(
      tester,
      path: AppRoutes.register,
      page: const RegisterPage(),
      authCubit: authCubit,
      settle: false,
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('on success updates the session and opens /subjects (AC1)', (
    tester,
  ) async {
    whenListen(
      registerCubit,
      Stream.fromIterable(const [
        RegisterState(status: AuthFormStatus.loading),
        RegisterState(status: AuthFormStatus.success, user: ana),
      ]),
      initialState: const RegisterState(),
    );

    await pumpRegister(tester);

    verify(() => authCubit.userUpdated(ana)).called(1);
    expect(find.text(stubRouteText(AppRoutes.subjects)), findsOneWidget);
  });

  testWidgets('stays on the page and shows the error when the email is used '
      '(AC2)', (tester) async {
    whenListen(
      registerCubit,
      Stream.fromIterable(const [
        RegisterState(status: AuthFormStatus.loading),
        RegisterState(
          status: AuthFormStatus.failure,
          errorMessage: 'This email is already used',
        ),
      ]),
      initialState: const RegisterState(),
    );

    await pumpRegister(tester);

    expect(find.byType(RegisterPage), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text('This email is already used'),
      ),
      findsOneWidget,
    );
  });
}
