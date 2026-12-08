import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;

  final note = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'TCP',
    content: 'Three-way handshake',
    updatedAt: DateTime(2026, 12, 1),
  );

  setUp(() => repository = MockNotesRepository());

  test('returns the note', () async {
    when(
      () => repository.getNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async => note);

    expect(await GetNote(repository)(subjectId: 's1', noteId: 'n1'), note);
  });

  test('throws NotFoundFailure when the note was deleted', () {
    when(
      () => repository.getNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenThrow(const NotFoundFailure('This note was deleted'));

    expect(
      GetNote(repository)(subjectId: 's1', noteId: 'gone'),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}
