import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/watch_notes.dart';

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

  test('returns the repository stream for the subject', () {
    when(() => repository.watchNotes(any()))
        .thenAnswer((_) => Stream.value([note]));

    expect(WatchNotes(repository)('s1'), emits([note]));
    verify(() => repository.watchNotes('s1')).called(1);
  });

  test('forwards a stream error as a Failure', () {
    when(() => repository.watchNotes(any())).thenAnswer(
      (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
    );

    expect(WatchNotes(repository)('s1'), emitsError(isA<NetworkFailure>()));
  });
}
