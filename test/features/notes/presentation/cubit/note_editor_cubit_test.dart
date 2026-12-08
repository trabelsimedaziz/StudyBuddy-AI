import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';

import '../../../../helpers/f2_mocks.dart';

void main() {
  late MockGetNote getNote;
  late MockCreateNote createNote;
  late MockUpdateNote updateNote;
  late MockDeleteNote deleteNote;

  const tcp = Note(id: 'n1', subjectId: 's1', title: 'TCP', content: 'Body');
  const offline = NetworkFailure('No connection. Try again.');

  setUp(() {
    getNote = MockGetNote();
    createNote = MockCreateNote();
    updateNote = MockUpdateNote();
    deleteNote = MockDeleteNote();
  });

  NoteEditorCubit build() => NoteEditorCubit(
    getNote: getNote,
    createNote: createNote,
    updateNote: updateNote,
    deleteNote: deleteNote,
  );

  void stubGet() => when(
    () => getNote(
      subjectId: any(named: 'subjectId'),
      noteId: any(named: 'noteId'),
    ),
  ).thenAnswer((_) async => tcp);

  When<Future<void>> whenCreate() => when(
    () => createNote(
      subjectId: any(named: 'subjectId'),
      title: any(named: 'title'),
      content: any(named: 'content'),
    ),
  );

  When<Future<void>> whenUpdate() => when(
    () => updateNote(
      subjectId: any(named: 'subjectId'),
      noteId: any(named: 'noteId'),
      title: any(named: 'title'),
      content: any(named: 'content'),
    ),
  );

  test('starts in loading', () {
    expect(build().state.status, NoteEditorStatus.loading);
  });

  group('open', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'a new note is ready at once without a fetch',
      build: build,
      act: (cubit) => cubit.open(subjectId: 's1'),
      expect: () => const [NoteEditorState()],
      verify: (_) => verifyZeroInteractions(getNote),
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'an existing note is fetched, then ready',
      setUp: stubGet,
      build: build,
      act: (cubit) => cubit.open(subjectId: 's1', noteId: 'n1'),
      expect: () => const [NoteEditorState(note: tcp)],
      verify: (_) =>
          verify(() => getNote(subjectId: 's1', noteId: 'n1')).called(1),
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits notFound when the note was deleted (spec § 7)',
      setUp: () => when(
        () => getNote(
          subjectId: any(named: 'subjectId'),
          noteId: any(named: 'noteId'),
        ),
      ).thenThrow(const NotFoundFailure('This note was deleted')),
      build: build,
      act: (cubit) => cubit.open(subjectId: 's1', noteId: 'gone'),
      expect: () => const [
        NoteEditorState(
          status: NoteEditorStatus.notFound,
          errorMessage: 'This note was deleted',
        ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits loadFailure, and retry fetches again',
      setUp: () {
        var calls = 0;
        when(
          () => getNote(
            subjectId: any(named: 'subjectId'),
            noteId: any(named: 'noteId'),
          ),
        ).thenAnswer((_) async => calls++ == 0 ? throw offline : tcp);
      },
      build: build,
      act: (cubit) async {
        await cubit.open(subjectId: 's1', noteId: 'n1');
        await cubit.retry();
      },
      expect: () => const [
        NoteEditorState(
          status: NoteEditorStatus.loadFailure,
          errorMessage: 'No connection. Try again.',
        ),
        NoteEditorState(status: NoteEditorStatus.loading),
        NoteEditorState(note: tcp),
      ],
    );
  });

  group('save', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'creates a new note: [saving, saved] (AC10)',
      setUp: () => whenCreate().thenAnswer((_) async {}),
      build: build,
      act: (cubit) async {
        await cubit.open(subjectId: 's1');
        await cubit.save(title: 'TCP', content: 'Body');
      },
      skip: 1,
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving),
        NoteEditorState(status: NoteEditorStatus.saved),
      ],
      verify: (_) {
        verify(() => createNote(subjectId: 's1', title: 'TCP', content: 'Body'))
            .called(1);
        verifyZeroInteractions(updateNote);
      },
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'updates an existing note: [saving, saved] (AC10)',
      setUp: () {
        stubGet();
        whenUpdate().thenAnswer((_) async {});
      },
      build: build,
      act: (cubit) async {
        await cubit.open(subjectId: 's1', noteId: 'n1');
        await cubit.save(title: 'UDP', content: 'New');
      },
      skip: 1,
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving, note: tcp),
        NoteEditorState(status: NoteEditorStatus.saved, note: tcp),
      ],
      verify: (_) {
        verify(
          () => updateNote(
            subjectId: 's1',
            noteId: 'n1',
            title: 'UDP',
            content: 'New',
          ),
        ).called(1);
        verifyZeroInteractions(createNote);
      },
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, actionFailure] on a validation failure (AC9)',
      setUp: () =>
          whenCreate().thenThrow(const ValidationFailure('Title is required')),
      build: build,
      act: (cubit) async {
        await cubit.open(subjectId: 's1');
        await cubit.save(title: '', content: '');
      },
      skip: 1,
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving),
        NoteEditorState(
          status: NoteEditorStatus.actionFailure,
          errorMessage: 'Title is required',
        ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, actionFailure] on a repository failure',
      setUp: () {
        stubGet();
        whenUpdate().thenThrow(offline);
      },
      build: build,
      act: (cubit) async {
        await cubit.open(subjectId: 's1', noteId: 'n1');
        await cubit.save(title: 'UDP', content: '');
      },
      skip: 1,
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving, note: tcp),
        NoteEditorState(
          status: NoteEditorStatus.actionFailure,
          note: tcp,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });

  group('delete', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [deleting, deleted] (AC13)',
      setUp: () {
        stubGet();
        when(
          () => deleteNote(
            subjectId: any(named: 'subjectId'),
            noteId: any(named: 'noteId'),
          ),
        ).thenAnswer((_) async {});
      },
      build: build,
      act: (cubit) async {
        await cubit.open(subjectId: 's1', noteId: 'n1');
        await cubit.delete();
      },
      skip: 1,
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.deleting, note: tcp),
        NoteEditorState(status: NoteEditorStatus.deleted, note: tcp),
      ],
      verify: (_) =>
          verify(() => deleteNote(subjectId: 's1', noteId: 'n1')).called(1),
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [deleting, actionFailure] on failure',
      setUp: () {
        stubGet();
        when(
          () => deleteNote(
            subjectId: any(named: 'subjectId'),
            noteId: any(named: 'noteId'),
          ),
        ).thenThrow(offline);
      },
      build: build,
      act: (cubit) async {
        await cubit.open(subjectId: 's1', noteId: 'n1');
        await cubit.delete();
      },
      skip: 1,
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.deleting, note: tcp),
        NoteEditorState(
          status: NoteEditorStatus.actionFailure,
          note: tcp,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'does nothing for a new note',
      build: build,
      act: (cubit) async {
        await cubit.open(subjectId: 's1');
        await cubit.delete();
      },
      skip: 1,
      expect: () => const <NoteEditorState>[],
      verify: (_) => verifyZeroInteractions(deleteNote),
    );
  });
}
