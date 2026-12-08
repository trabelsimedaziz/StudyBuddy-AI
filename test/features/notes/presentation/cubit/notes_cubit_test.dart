import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';

import '../../../../helpers/f2_mocks.dart';

void main() {
  late MockWatchNotes watchNotes;

  const tcp = Note(id: 'n1', subjectId: 's1', title: 'TCP', content: '');
  const offline = NetworkFailure('No connection. Try again.');

  setUp(() => watchNotes = MockWatchNotes());

  blocTest<NotesCubit, NotesState>(
    'emits [loading, success] with the subject name and its notes (AC6)',
    setUp: () =>
        when(() => watchNotes(any())).thenAnswer((_) => Stream.value([tcp])),
    build: () => NotesCubit(watchNotes: watchNotes),
    act: (cubit) => cubit.load('s1', subjectName: 'Networks'),
    expect: () => const [
      NotesState(status: NotesStatus.loading, subjectName: 'Networks'),
      NotesState(
        status: NotesStatus.success,
        subjectName: 'Networks',
        notes: [tcp],
      ),
    ],
    verify: (_) => verify(() => watchNotes('s1')).called(1),
  );

  blocTest<NotesCubit, NotesState>(
    'emits [loading, success] with no notes and no name (AC7)',
    setUp: () =>
        when(() => watchNotes(any())).thenAnswer((_) => Stream.value([])),
    build: () => NotesCubit(watchNotes: watchNotes),
    act: (cubit) => cubit.load('s1'),
    expect: () => const [
      NotesState(status: NotesStatus.loading),
      NotesState(status: NotesStatus.success),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'emits [loading, failure] when the stream fails',
    setUp: () =>
        when(() => watchNotes(any())).thenAnswer((_) => Stream.error(offline)),
    build: () => NotesCubit(watchNotes: watchNotes),
    act: (cubit) => cubit.load('s1'),
    expect: () => const [
      NotesState(status: NotesStatus.loading),
      NotesState(
        status: NotesStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'retry reloads the same subject and keeps its name',
    setUp: () {
      var calls = 0;
      when(() => watchNotes(any())).thenAnswer(
        (_) => calls++ == 0 ? Stream.error(offline) : Stream.value([tcp]),
      );
    },
    build: () => NotesCubit(watchNotes: watchNotes),
    act: (cubit) async {
      await cubit.load('s1', subjectName: 'Networks');
      await Future<void>.delayed(Duration.zero);
      await cubit.retry();
    },
    skip: 2,
    expect: () => const [
      NotesState(status: NotesStatus.loading, subjectName: 'Networks'),
      NotesState(
        status: NotesStatus.success,
        subjectName: 'Networks',
        notes: [tcp],
      ),
    ],
    verify: (_) => verify(() => watchNotes('s1')).called(2),
  );

  blocTest<NotesCubit, NotesState>(
    'subjectRenamed updates the title',
    build: () => NotesCubit(watchNotes: watchNotes),
    act: (cubit) => cubit.subjectRenamed('Algebra'),
    expect: () => const [NotesState(subjectName: 'Algebra')],
  );
}
