import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/delete_note.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;

  setUp(() => repository = MockNotesRepository());

  test('deletes the note', () async {
    when(
      () => repository.deleteNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async {});

    await DeleteNote(repository)(subjectId: 's1', noteId: 'n1');

    verify(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
        .called(1);
  });

  test('lets a repository Failure through', () {
    when(
      () => repository.deleteNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(
      DeleteNote(repository)(subjectId: 's1', noteId: 'n1'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
