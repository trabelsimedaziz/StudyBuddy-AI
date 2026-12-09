import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/count_subject_notes.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;

  setUp(() => repository = MockSubjectsRepository());

  test('returns the number of notes in the subject', () async {
    when(() => repository.countNotes(any())).thenAnswer((_) async => 3);

    expect(await CountSubjectNotes(repository)('s1'), 3);
    verify(() => repository.countNotes('s1')).called(1);
  });

  test('lets a repository Failure through', () {
    when(() => repository.countNotes(any()))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(CountSubjectNotes(repository)('s1'), throwsA(isA<NetworkFailure>()));
  });
}
