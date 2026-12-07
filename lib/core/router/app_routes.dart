/// Route paths (docs/product/features.md § Screen map).
abstract final class AppRoutes {
  /// Shown while the first auth-state event is pending at startup.
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String subjects = '/subjects';
  static const String profile = '/profile';

  /// Reachable while signed out.
  static const Set<String> public = {login, register, forgotPassword};
}
