import '../../../../core/error/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String email,
    required String password,
  }) async {
    final emailError = AuthValidators.validateEmail(email);
    if (emailError != null) throw ValidationFailure(emailError);
    final passwordError = AuthValidators.validateSignInPassword(password);
    if (passwordError != null) throw ValidationFailure(passwordError);

    return _repository.signIn(
      email: AuthValidators.normalizeEmail(email),
      password: password,
    );
  }
}
