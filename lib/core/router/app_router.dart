import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Route paths. Screens are added per feature; these are placeholders.
abstract final class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String subjects = '/subjects';
  static const String profile = '/profile';
}

/// TODO(Step 2): add the auth redirect (signed out -> /login) driven by
/// AuthRepository.authStateChanges via refreshListenable.
GoRouter buildAppRouter() => GoRouter(
  initialLocation: AppRoutes.subjects,
  routes: [
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const _PlaceholderPage(title: 'Login'),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => const _PlaceholderPage(title: 'Register'),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (context, state) =>
          const _PlaceholderPage(title: 'Forgot password'),
    ),
    GoRoute(
      path: AppRoutes.subjects,
      builder: (context, state) => const _PlaceholderPage(title: 'Subjects'),
    ),
    GoRoute(
      path: AppRoutes.profile,
      builder: (context, state) => const _PlaceholderPage(title: 'Profile'),
    ),
  ],
);

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}
