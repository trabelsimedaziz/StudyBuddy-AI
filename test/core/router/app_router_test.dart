import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/core/router/app_routes.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/login_page.dart';
import 'package:studybuddy/features/auth/presentation/pages/profile_page.dart';
import 'package:studybuddy/features/auth/presentation/pages/splash_page.dart';

import '../../features/auth/presentation/auth_test_helpers.dart';

void main() {
  group('authRedirect', () {
    const cases = <(AuthStatus, String, String?)>[
      // Startup: wait on the splash screen (AC7).
      (AuthStatus.unknown, AppRoutes.subjects, AppRoutes.splash),
      (AuthStatus.unknown, AppRoutes.login, AppRoutes.splash),
      (AuthStatus.unknown, AppRoutes.splash, null),
      // Signed out: protected routes go to /login (AC8).
      (AuthStatus.unauthenticated, AppRoutes.subjects, AppRoutes.login),
      (AuthStatus.unauthenticated, AppRoutes.profile, AppRoutes.login),
      (AuthStatus.unauthenticated, AppRoutes.splash, AppRoutes.login),
      (AuthStatus.unauthenticated, AppRoutes.login, null),
      (AuthStatus.unauthenticated, AppRoutes.register, null),
      (AuthStatus.unauthenticated, AppRoutes.forgotPassword, null),
      // Signed in: leave the signed-out screens for /subjects (AC4).
      (AuthStatus.authenticated, AppRoutes.splash, AppRoutes.subjects),
      (AuthStatus.authenticated, AppRoutes.login, AppRoutes.subjects),
      (AuthStatus.authenticated, AppRoutes.forgotPassword, AppRoutes.subjects),
      (AuthStatus.authenticated, AppRoutes.subjects, null),
      (AuthStatus.authenticated, AppRoutes.profile, null),
      // Register navigates itself once the profile is written (AC1).
      (AuthStatus.authenticated, AppRoutes.register, null),
    ];

    for (final (status, location, expected) in cases) {
      test('${status.name} at $location -> ${expected ?? 'stay'}', () {
        expect(authRedirect(status: status, location: location), expected);
      });
    }
  });

  group('buildAppRouter', () {
    const ana = AppUser(id: 'uid-1', email: 'ana@uni.edu', displayName: 'Ana');
    const signedIn = AuthState(status: AuthStatus.authenticated, user: ana);
    const signedOut = AuthState(status: AuthStatus.unauthenticated);

    late MockAuthCubit authCubit;
    late StreamController<AuthState> states;
    late GoRouter router;

    setUp(() {
      authCubit = MockAuthCubit();
      states = StreamController<AuthState>.broadcast();

      final loginCubit = MockLoginCubit();
      when(() => loginCubit.state).thenReturn(const LoginState());
      final profileCubit = MockProfileCubit();
      when(() => profileCubit.state).thenReturn(const ProfileState());
      sl
        ..registerFactory<LoginCubit>(() => loginCubit)
        ..registerFactory<ProfileCubit>(() => profileCubit);
    });

    tearDown(() async {
      router.dispose();
      await states.close();
      await sl.reset();
    });

    Future<void> pumpApp(WidgetTester tester, AuthState initial) async {
      whenListen<AuthState>(authCubit, states.stream, initialState: initial);
      router = buildAppRouter(authCubit);
      await tester.pumpWidget(
        BlocProvider<AuthCubit>.value(
          value: authCubit,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();
    }

    Future<void> emit(WidgetTester tester, AuthState state) async {
      states.add(state);
      await tester.pump();
      await tester.pump();
    }

    testWidgets('waits on the splash, then opens /subjects for a returning '
        'user without showing /login (AC7)', (tester) async {
      await pumpApp(tester, const AuthState());
      expect(find.byType(SplashPage), findsOneWidget);

      await emit(tester, signedIn);

      expect(find.text('Subjects'), findsWidgets);
      expect(find.byType(LoginPage), findsNothing);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.subjects,
      );
    });

    testWidgets('sends a signed-out user from a protected route to /login '
        '(AC8)', (tester) async {
      await pumpApp(tester, const AuthState());

      await emit(tester, signedOut);

      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets('signing out from /profile lands on /login with nothing to '
        'go back to (AC12)', (tester) async {
      await pumpApp(tester, signedIn);
      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);

      await emit(tester, signedOut);
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
      expect(router.canPop(), isFalse);
    });
  });
}
