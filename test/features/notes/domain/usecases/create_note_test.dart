import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/create_note.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;

  setUp(() => repository = MockNotesRepository());

  void stubCreate() => when(
    () => repository.createNote(
      subjectId: any(named: 'subjectId'),
      title: any(named: 'title'),
      content: any(named: 'content'),
    ),
  ).thenAnswer((_) async {});

  test('trims the title, keeps the content and creates the note', () async {
    stubCreate();

    await CreateNote(repository)(
      subjectId: 's1',
      title: '  TCP ',
      content: '  body\n',
    );

    verify(
      () => repository.createNote(
        subjectId: 's1',
        title: 'TCP',
        content: '  body\n',
      ),
    ).called(1);
  });

  test('throws ValidationFailure for a blank title and calls nothing', () {
    expect(
      CreateNote(repository)(subjectId: 's1', title: ' ', content: 'x'),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'Title is required',
        ),
      ),
    );
    verifyZeroInteractions(repository);
  });

  test('throws ValidationFailure for content over 20 000 characters', () {
    expect(
      CreateNote(repository)(
        subjectId: 's1',
        title: 'TCP',
        content: 'x' * 20001,
      ),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(repository);
  });

  test('lets a repository Failure through', () {
    when(
      () => repository.createNote(
        subjectId: any(named: 'subjectId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(
      CreateNote(repository)(subjectId: 's1', title: 'TCP', content: ''),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
