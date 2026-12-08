import '../../../../core/error/failure.dart';
import '../repositories/subjects_repository.dart';
import '../validators/subject_validators.dart';

class CreateSubject {
  const CreateSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String name, required int colorValue}) async {
    final nameError = SubjectValidators.validateName(name);
    if (nameError != null) throw ValidationFailure(nameError);
    final colorError = SubjectValidators.validateColor(colorValue);
    if (colorError != null) throw ValidationFailure(colorError);

    return _repository.createSubject(name: name.trim(), colorValue: colorValue);
  }
}
