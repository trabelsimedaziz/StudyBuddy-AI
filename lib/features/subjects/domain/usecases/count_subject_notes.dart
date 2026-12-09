import '../repositories/subjects_repository.dart';

class CountSubjectNotes {
  const CountSubjectNotes(this._repository);

  final SubjectsRepository _repository;

  Future<int> call(String subjectId) async => _repository.countNotes(subjectId);
}
