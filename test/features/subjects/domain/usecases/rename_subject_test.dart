import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;

  setUp(() => repository = MockSubjectsRepository());

  test('trims the name and renames the subject', () async {
    when(
      () => repository.renameSubject(
        subjectId: any(named: 'subjectId'),
        name: any(named: 'name'),
      ),
    ).thenAnswer((_) async {});

    await RenameSubject(repository)(subjectId: 's1', name: ' Algebra ');

    verify(() => repository.renameSubject(subjectId: 's1', name: 'Algebra'))
        .called(1);
  });

  test('throws ValidationFailure for a name over 40 characters', () {
    expect(
      RenameSubject(repository)(subjectId: 's1', name: 'x' * 41),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(repository);
  });

  test('lets a repository Failure through', () {
    when(
      () => repository.renameSubject(
        subjectId: any(named: 'subjectId'),
        name: any(named: 'name'),
      ),
    ).thenThrow(const NotFoundFailure('This subject was deleted'));

    expect(
      RenameSubject(repository)(subjectId: 's1', name: 'Algebra'),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}
