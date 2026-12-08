import '../../../../core/error/failure.dart';
import '../repositories/subjects_repository.dart';
import '../validators/subject_validators.dart';

class RenameSubject {
  const RenameSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String subjectId, required String name}) async {
    final nameError = SubjectValidators.validateName(name);
    if (nameError != null) throw ValidationFailure(nameError);

    return _repository.renameSubject(subjectId: subjectId, name: name.trim());
  }
}
