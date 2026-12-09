import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_routes.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_form_status.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/profile_page.dart';

import '../auth_test_helpers.dart';

void main() {
  late MockProfileCubit profileCubit;
  late MockAuthCubit authCubit;

  const ana = AppUser(id: 'uid-1', email: 'ana@uni.edu', displayName: 'Ana');
  const signedIn = AuthState(status: AuthStatus.authenticated, user: ana);

  setUpAll(() => registerFallbackValue(ana));

  setUp(() {
    profileCubit = MockProfileCubit();
    authCubit = MockAuthCubit();
    when(() => authCubit.state).thenReturn(signedIn);
    when(() => authCubit.signOut()).thenAnswer((_) async {});
    when(() => profileCubit.state).thenReturn(const ProfileState());
    when(() => profileCubit.save(any())).thenAnswer((_) async {});
    sl.registerFactory<ProfileCubit>(() => profileCubit);
  });

  tearDown(() => sl.reset());

  Future<void> pumpProfile(WidgetTester tester) => pumpRoutedPage(
    tester,
    path: AppRoutes.profile,
    page: const ProfilePage(),
    authCubit: authCubit,
  );

  Finder nameField() => find.widgetWithText(TextFormField, 'Name');

  testWidgets('shows the avatar initial, name and read-only email (AC10)', (
    tester,
  ) async {
    await pumpProfile(tester);

    expect(find.text('A'), findsOneWidget);
    expect(
      find.descendant(of: nameField(), matching: find.text('Ana')),
      findsOneWidget,
    );
    final email = tester.widget<TextField>(
      find.descendant(
        of: find.widgetWithText(TextFormField, 'Email'),
        matching: find.byType(TextField),
      ),
    );
    expect(email.controller?.text, 'ana@uni.edu');
    expect(email.readOnly, isTrue);
    expect(email.enabled, isFalse);
  });

  testWidgets('shows a progress indicator while the user is loading', (
    tester,
  ) async {
    when(() => authCubit.state).thenReturn(const AuthState());

    await pumpRoutedPage(
      tester,
      path: AppRoutes.profile,
      page: const ProfilePage(),
      authCubit: authCubit,
      settle: false,
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(nameField(), findsNothing);
  });

  testWidgets('saves a valid new name', (tester) async {
    await pumpProfile(tester);

    await tester.enterText(nameField(), 'Bea');
    await tester.tap(find.text('Save'));
    await tester.pump();

    verify(() => profileCubit.save('Bea')).called(1);
  });

  testWidgets('shows a field error and does not save an invalid name', (
    tester,
  ) async {
    await pumpProfile(tester);

    await tester.enterText(nameField(), 'B');
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Name must be 2 to 40 characters'), findsOneWidget);
    verifyNever(() => profileCubit.save(any()));
  });

  testWidgets('on save success updates the session user and confirms (AC11)', (
    tester,
  ) async {
    whenListen(
      profileCubit,
      Stream.fromIterable(const [
        ProfileState(status: AuthFormStatus.loading),
        ProfileState(status: AuthFormStatus.success, savedDisplayName: 'Bea'),
      ]),
      initialState: const ProfileState(),
    );

    await pumpProfile(tester);

    verify(
      () => authCubit.userUpdated(
        const AppUser(id: 'uid-1', email: 'ana@uni.edu', displayName: 'Bea'),
      ),
    ).called(1);
    expect(find.text('Profile saved'), findsOneWidget);
  });

  testWidgets('shows the error in a snackbar when saving fails', (
    tester,
  ) async {
    whenListen(
      profileCubit,
      Stream.fromIterable(const [
        ProfileState(status: AuthFormStatus.loading),
        ProfileState(
          status: AuthFormStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ]),
      initialState: const ProfileState(),
    );

    await pumpProfile(tester);

    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text('No connection. Try again.'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Sign out asks the session Cubit to sign out (AC12)', (
    tester,
  ) async {
    await pumpProfile(tester);

    await tester.tap(find.text('Sign out'));
    await tester.pump();

    verify(() => authCubit.signOut()).called(1);
  });

  testWidgets('shows a sign-out error in a snackbar', (tester) async {
    whenListen(
      authCubit,
      Stream.fromIterable([
        signedIn.copyWith(errorMessage: 'No connection. Try again.'),
      ]),
      initialState: signedIn,
    );

    await pumpProfile(tester);

    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text('No connection. Try again.'),
      ),
      findsOneWidget,
    );
  });
}
