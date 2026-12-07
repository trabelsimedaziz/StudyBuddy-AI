import '../../../../core/error/failure.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

class SendPasswordReset {
  const SendPasswordReset(this._repository);

  final AuthRepository _repository;

  Future<void> call(String email) async {
    final emailError = AuthValidators.validateEmail(email);
    if (emailError != null) throw ValidationFailure(emailError);

    return _repository.sendPasswordReset(AuthValidators.normalizeEmail(email));
  }
}
