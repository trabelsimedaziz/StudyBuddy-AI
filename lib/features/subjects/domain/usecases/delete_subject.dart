import '../repositories/subjects_repository.dart';

class DeleteSubject {
  const DeleteSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call(String subjectId) async =>
      _repository.deleteSubject(subjectId);
}
