import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_state.dart';

import '../../../../helpers/f2_mocks.dart';
import '../../../../helpers/f3_mocks.dart';

void main() {
  late MockGetNote getNote;

  const offline = NetworkFailure('No connection. Try again.');

  setUp(() => getNote = MockGetNote());

  StudyHubCubit build() => StudyHubCubit(getNote: getNote);

  When<Future<dynamic>> whenGet() => when(
    () => getNote(
      subjectId: any(named: 'subjectId'),
      noteId: any(named: 'noteId'),
    ),
  );

  test('starts in loading', () {
    expect(build().state, const StudyHubState());
    expect(build().state.status, StudyHubStatus.loading);
  });

  blocTest<StudyHubCubit, StudyHubState>(
    'open emits [loaded] with the note (AC1)',
    setUp: () => whenGet().thenAnswer((_) async => longNote),
    build: build,
    act: (cubit) => cubit.open(subjectId: 's1', noteId: 'n1'),
    expect: () => [
      StudyHubState(status: StudyHubStatus.loaded, note: longNote),
    ],
    verify: (_) =>
        verify(() => getNote(subjectId: 's1', noteId: 'n1')).called(1),
  );

  blocTest<StudyHubCubit, StudyHubState>(
    'open emits [failure] when the note cannot be read',
    setUp: () => whenGet().thenThrow(offline),
    build: build,
    act: (cubit) => cubit.open(subjectId: 's1', noteId: 'n1'),
    expect: () => [
      const StudyHubState(
        status: StudyHubStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<StudyHubCubit, StudyHubState>(
    'open emits [notFound] when the note was deleted',
    setUp: () =>
        whenGet().thenThrow(const NotFoundFailure('This note was deleted')),
    build: build,
    act: (cubit) => cubit.open(subjectId: 's1', noteId: 'n1'),
    expect: () => [
      const StudyHubState(
        status: StudyHubStatus.notFound,
        errorMessage: 'This note was deleted',
      ),
    ],
  );

  blocTest<StudyHubCubit, StudyHubState>(
    'retry after a failure emits [loading, loaded]',
    setUp: () {
      var calls = 0;
      whenGet().thenAnswer((_) async {
        if (calls++ == 0) throw offline;
        return longNote;
      });
    },
    build: build,
    act: (cubit) async {
      await cubit.open(subjectId: 's1', noteId: 'n1');
      await cubit.retry();
    },
    skip: 1,
    expect: () => [
      const StudyHubState(),
      StudyHubState(status: StudyHubStatus.loaded, note: longNote),
    ],
  );
}
