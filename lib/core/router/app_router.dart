import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import 'app_routes.dart';

/// Where to send the user for [status] at [location], or null to stay.
///
/// - unknown (startup) → splash, so a signed-in user never sees /login (AC7)
/// - signed out on a protected route → /login (AC8)
/// - signed in on splash, /login or /forgot-password → /subjects (AC4)
///
/// /register is left alone when signed in: the account exists before its
/// profile is written, and the page must stay to show a failed write. It
/// navigates to /subjects itself on success (AC1).
String? authRedirect({required AuthStatus status, required String location}) {
  switch (status) {
    case AuthStatus.unknown:
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    case AuthStatus.unauthenticated:
      return AppRoutes.public.contains(location) ? null : AppRoutes.login;
    case AuthStatus.authenticated:
      const leaveWhenSignedIn = {
        AppRoutes.splash,
        AppRoutes.login,
        AppRoutes.forgotPassword,
      };
      return leaveWhenSignedIn.contains(location) ? AppRoutes.subjects : null;
  }
}

GoRouter buildAppRouter(AuthCubit authCubit) => GoRouter(
  initialLocation: AppRoutes.subjects,
  refreshListenable: _StreamListenable(authCubit.stream),
  redirect: (context, state) => authRedirect(
    status: authCubit.state.status,
    location: state.matchedLocation,
  ),
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: AppRoutes.subjects,
      builder: (context, state) => const _SubjectsPlaceholderPage(),
    ),
    GoRoute(
      path: AppRoutes.profile,
      builder: (context, state) => const ProfilePage(),
    ),
  ],
);

/// Re-runs the redirect on every auth state change.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// TODO(F2): replace with the subjects list (docs/specs/subjects-notes.md).
class _SubjectsPlaceholderPage extends StatelessWidget {
  const _SubjectsPlaceholderPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person),
            onPressed: () => context.push(AppRoutes.profile),
          ),
        ],
      ),
      body: const Center(child: Text('Subjects')),
    );
  }
}
