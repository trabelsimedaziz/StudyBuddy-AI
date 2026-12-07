import '../../../../core/error/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

class Register {
  const Register(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final nameError = AuthValidators.validateName(displayName);
    if (nameError != null) throw ValidationFailure(nameError);
    final emailError = AuthValidators.validateEmail(email);
    if (emailError != null) throw ValidationFailure(emailError);
    final passwordError = AuthValidators.validatePassword(password);
    if (passwordError != null) throw ValidationFailure(passwordError);
    final confirmError = AuthValidators.validatePasswordConfirmation(
      password,
      confirmPassword,
    );
    if (confirmError != null) throw ValidationFailure(confirmError);

    return _repository.register(
      displayName: displayName.trim(),
      email: AuthValidators.normalizeEmail(email),
      password: password,
    );
  }
}
