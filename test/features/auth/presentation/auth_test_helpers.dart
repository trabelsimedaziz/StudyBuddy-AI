import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/core/router/app_routes.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';

class MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

class MockRegisterCubit extends MockCubit<RegisterState>
    implements RegisterCubit {}

class MockForgotPasswordCubit extends MockCubit<ForgotPasswordState>
    implements ForgotPasswordCubit {}

class MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

/// Text shown by the stand-in for every route other than the one under test.
String stubRouteText(String path) => 'route $path';

/// Pumps [page] at [path] inside a real GoRouter, so `context.go` and
/// `context.push` work. Pass `settle: false` when a spinner is on screen. Every other app route shows [stubRouteText].
Future<void> pumpRoutedPage(
  WidgetTester tester, {
  required String path,
  required Widget page,
  required AuthCubit authCubit,
  bool settle = true,
}) async {
  const allPaths = [
    AppRoutes.splash,
    AppRoutes.login,
    AppRoutes.register,
    AppRoutes.forgotPassword,
    AppRoutes.subjects,
    AppRoutes.profile,
  ];
  final router = GoRouter(
    initialLocation: path,
    routes: [
      for (final p in allPaths)
        GoRoute(
          path: p,
          builder: (context, state) =>
              p == path ? page : Scaffold(body: Text(stubRouteText(p))),
        ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    BlocProvider<AuthCubit>.value(
      value: authCubit,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  // A spinning progress indicator never settles: pump frames instead.
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }
}
