import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/summarize_note.dart';

import '../../../../helpers/f3_mocks.dart';

void main() {
  late MockStudyAiRepository ai;
  late MockNotesRepository notes;
  late SummarizeNote summarizeNote;

  setUpAll(() => registerFallbackValue(longNote));

  setUp(() {
    ai = MockStudyAiRepository();
    notes = MockNotesRepository();
    summarizeNote = SummarizeNote(ai, notes);
  });

  When<Future<void>> whenSave() => when(
    () => notes.updateSummary(
      subjectId: any(named: 'subjectId'),
      noteId: any(named: 'noteId'),
      summary: any(named: 'summary'),
    ),
  );

  test('returns the summary and saves it on the note (AC3)', () async {
    when(() => ai.summarize(any())).thenAnswer((_) async => 'A\nB\nC');
    whenSave().thenAnswer((_) async {});

    final summary = await summarizeNote(longNote);

    expect(summary, 'A\nB\nC');
    verify(() => ai.summarize(longNote)).called(1);
    verify(
      () => notes.updateSummary(
        subjectId: 's1',
        noteId: 'n1',
        summary: 'A\nB\nC',
      ),
    ).called(1);
  });

  test('throws AiFailure and saves nothing when generation fails', () async {
    when(() => ai.summarize(any()))
        .thenThrow(const AiFailure('AI couldn\'t generate this. Try again.'));

    await expectLater(summarizeNote(longNote), throwsA(isA<AiFailure>()));
    verifyZeroInteractions(notes);
  });

  test('throws ValidationFailure without calling AI for a short note '
      '(AC2)', () async {
    await expectLater(
      summarizeNote(shortNote),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'Write at least 200 characters to use AI tools',
        ),
      ),
    );
    verifyZeroInteractions(ai);
    verifyZeroInteractions(notes);
  });

  test('lets a Failure from saving the summary through', () async {
    when(() => ai.summarize(any())).thenAnswer((_) async => 'A\nB\nC');
    whenSave().thenThrow(const AuthFailure('You are signed out'));

    await expectLater(summarizeNote(longNote), throwsA(isA<AuthFailure>()));
  });
}
