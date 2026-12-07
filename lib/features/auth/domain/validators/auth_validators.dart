/// Pure-Dart form rules for auth (docs/specs/auth-profile.md, AC3).
/// Each rule returns an error message, or null when the value is valid.
abstract final class AuthValidators {
  static const int nameMinLength = 2;
  static const int nameMaxLength = 40;
  static const int passwordMinLength = 8;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Trim and lowercase before sending to the backend.
  static String normalizeEmail(String email) => email.trim().toLowerCase();

  static String? validateName(String name) {
    final length = name.trim().length;
    if (length < nameMinLength || length > nameMaxLength) {
      return 'Name must be $nameMinLength to $nameMaxLength characters';
    }
    return null;
  }

  static String? validateEmail(String email) {
    if (!_emailPattern.hasMatch(normalizeEmail(email))) {
      return 'Enter a valid email';
    }
    return null;
  }

  static String? validatePassword(String password) {
    if (password.length < passwordMinLength) {
      return 'Password must be at least $passwordMinLength characters';
    }
    return null;
  }

  static String? validatePasswordConfirmation(
    String password,
    String confirmation,
  ) {
    return password == confirmation ? null : 'Passwords do not match';
  }

  /// Sign-in does not enforce the registration password length.
  static String? validateSignInPassword(String password) {
    return password.isEmpty ? 'Enter your password' : null;
  }
}
