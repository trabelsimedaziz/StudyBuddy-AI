import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/update_note.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;

  setUp(() => repository = MockNotesRepository());

  test('trims the title and updates the note', () async {
    when(
      () => repository.updateNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    ).thenAnswer((_) async {});

    await UpdateNote(repository)(
      subjectId: 's1',
      noteId: 'n1',
      title: ' UDP ',
      content: 'body',
    );

    verify(
      () => repository.updateNote(
        subjectId: 's1',
        noteId: 'n1',
        title: 'UDP',
        content: 'body',
      ),
    ).called(1);
  });

  test('throws ValidationFailure for a title over 80 characters', () {
    expect(
      UpdateNote(repository)(
        subjectId: 's1',
        noteId: 'n1',
        title: 'x' * 81,
        content: '',
      ),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(repository);
  });

  test('lets a repository Failure through', () {
    when(
      () => repository.updateNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    ).thenThrow(const NotFoundFailure('This note was deleted'));

    expect(
      UpdateNote(repository)(
        subjectId: 's1',
        noteId: 'n1',
        title: 'UDP',
        content: '',
      ),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}
