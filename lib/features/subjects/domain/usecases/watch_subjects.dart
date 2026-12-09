import '../entities/subject.dart';
import '../repositories/subjects_repository.dart';

class WatchSubjects {
  const WatchSubjects(this._repository);

  final SubjectsRepository _repository;

  Stream<List<Subject>> call() => _repository.watchSubjects();
}
