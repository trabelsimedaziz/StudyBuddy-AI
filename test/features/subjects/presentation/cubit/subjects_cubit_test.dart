import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';

import '../../../../helpers/f2_mocks.dart';

void main() {
  late MockWatchSubjects watchSubjects;
  late MockCreateSubject createSubject;
  late MockRenameSubject renameSubject;
  late MockDeleteSubject deleteSubject;
  late MockCountSubjectNotes countSubjectNotes;

  const networks = Subject(id: 's1', name: 'Networks', colorValue: 1);
  const offline = NetworkFailure('No connection. Try again.');

  setUp(() {
    watchSubjects = MockWatchSubjects();
    createSubject = MockCreateSubject();
    renameSubject = MockRenameSubject();
    deleteSubject = MockDeleteSubject();
    countSubjectNotes = MockCountSubjectNotes();
  });

  SubjectsCubit build() => SubjectsCubit(
    watchSubjects: watchSubjects,
    createSubject: createSubject,
    renameSubject: renameSubject,
    deleteSubject: deleteSubject,
    countSubjectNotes: countSubjectNotes,
  );

  group('load', () {
    blocTest<SubjectsCubit, SubjectsState>(
      'emits [loading, success] with the streamed subjects',
      setUp: () =>
          when(() => watchSubjects())
              .thenAnswer((_) => Stream.value([networks])),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [
        SubjectsState(status: SubjectsStatus.loading),
        SubjectsState(status: SubjectsStatus.success, subjects: [networks]),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'emits [loading, success] with an empty list (AC1)',
      setUp: () =>
          when(() => watchSubjects()).thenAnswer((_) => Stream.value([])),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [
        SubjectsState(status: SubjectsStatus.loading),
        SubjectsState(status: SubjectsStatus.success),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'emits [loading, failure] when the stream fails',
      setUp: () =>
          when(() => watchSubjects()).thenAnswer((_) => Stream.error(offline)),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [
        SubjectsState(status: SubjectsStatus.loading),
        SubjectsState(
          status: SubjectsStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'retry after a failure subscribes again and succeeds',
      setUp: () {
        var calls = 0;
        when(() => watchSubjects()).thenAnswer(
          (_) =>
              calls++ == 0 ? Stream.error(offline) : Stream.value([networks]),
        );
      },
      build: build,
      act: (cubit) async {
        await cubit.load();
        await Future<void>.delayed(Duration.zero);
        await cubit.load();
      },
      expect: () => const [
        SubjectsState(status: SubjectsStatus.loading),
        SubjectsState(
          status: SubjectsStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
        SubjectsState(status: SubjectsStatus.loading),
        SubjectsState(status: SubjectsStatus.success, subjects: [networks]),
      ],
    );

    test('close cancels the subscription', () async {
      final controller = StreamController<List<Subject>>();
      when(() => watchSubjects()).thenAnswer((_) => controller.stream);
      final cubit = build();
      await cubit.load();
      expect(controller.hasListener, isTrue);

      await cubit.close();

      expect(controller.hasListener, isFalse);
      await controller.close();
    });
  });

  group('create', () {
    test('returns true and emits nothing on success', () async {
      when(
        () => createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      ).thenAnswer((_) async {});
      final cubit = build();
      final states = <SubjectsState>[];
      final sub = cubit.stream.listen(states.add);

      expect(await cubit.create(name: 'Networks', colorValue: 1), isTrue);

      verify(() => createSubject(name: 'Networks', colorValue: 1)).called(1);
      await sub.cancel();
      expect(states, isEmpty);
      await cubit.close();
    });

    blocTest<SubjectsCubit, SubjectsState>(
      'emits the action error on failure',
      setUp: () => when(
        () => createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      ).thenThrow(const ValidationFailure('Name is required')),
      build: build,
      act: (cubit) => cubit.create(name: '', colorValue: 1),
      expect: () => const [SubjectsState(actionError: 'Name is required')],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'shows the same error again on a second failure',
      setUp: () => when(
        () => createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      ).thenThrow(offline),
      build: build,
      act: (cubit) async {
        await cubit.create(name: 'A', colorValue: 1);
        await cubit.create(name: 'A', colorValue: 1);
      },
      expect: () => const [
        SubjectsState(actionError: 'No connection. Try again.'),
        SubjectsState(),
        SubjectsState(actionError: 'No connection. Try again.'),
      ],
    );
  });

  group('rename', () {
    test('returns true on success', () async {
      when(
        () => renameSubject(
          subjectId: any(named: 'subjectId'),
          name: any(named: 'name'),
        ),
      ).thenAnswer((_) async {});
      final cubit = build();

      expect(await cubit.rename(subjectId: 's1', name: 'Algebra'), isTrue);
      verify(() => renameSubject(subjectId: 's1', name: 'Algebra')).called(1);
      await cubit.close();
    });

    blocTest<SubjectsCubit, SubjectsState>(
      'emits the action error and returns false on failure',
      setUp: () => when(
        () => renameSubject(
          subjectId: any(named: 'subjectId'),
          name: any(named: 'name'),
        ),
      ).thenThrow(offline),
      build: build,
      act: (cubit) async =>
          expect(await cubit.rename(subjectId: 's1', name: 'A'), isFalse),
      expect: () => const [
        SubjectsState(actionError: 'No connection. Try again.'),
      ],
    );
  });

  group('delete', () {
    test('returns true on success', () async {
      when(() => deleteSubject(any())).thenAnswer((_) async {});
      final cubit = build();

      expect(await cubit.delete('s1'), isTrue);
      verify(() => deleteSubject('s1')).called(1);
      await cubit.close();
    });

    blocTest<SubjectsCubit, SubjectsState>(
      'emits the action error and returns false on failure',
      setUp: () => when(() => deleteSubject(any())).thenThrow(offline),
      build: build,
      act: (cubit) async => expect(await cubit.delete('s1'), isFalse),
      expect: () => const [
        SubjectsState(actionError: 'No connection. Try again.'),
      ],
    );
  });

  group('countNotes', () {
    test('returns the count', () async {
      when(() => countSubjectNotes(any())).thenAnswer((_) async => 4);
      final cubit = build();

      expect(await cubit.countNotes('s1'), 4);
      await cubit.close();
    });

    blocTest<SubjectsCubit, SubjectsState>(
      'returns null and emits the action error on failure',
      setUp: () => when(() => countSubjectNotes(any())).thenThrow(offline),
      build: build,
      act: (cubit) async => expect(await cubit.countNotes('s1'), isNull),
      expect: () => const [
        SubjectsState(actionError: 'No connection. Try again.'),
      ],
    );
  });
}
