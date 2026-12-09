import '../../../../core/error/failure.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

class UpdateDisplayName {
  const UpdateDisplayName(this._repository);

  final AuthRepository _repository;

  Future<void> call(String displayName) async {
    final nameError = AuthValidators.validateName(displayName);
    if (nameError != null) throw ValidationFailure(nameError);

    return _repository.updateDisplayName(displayName.trim());
  }
}
