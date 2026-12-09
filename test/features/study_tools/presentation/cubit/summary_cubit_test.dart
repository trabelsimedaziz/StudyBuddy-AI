import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';

import '../../../../helpers/f3_mocks.dart';

void main() {
  late MockSummarizeNote summarizeNote;

  final now = DateTime.utc(2026, 12, 9, 12);
  const aiError = AiFailure("AI couldn't generate this. Try again.");

  setUpAll(() => registerFallbackValue(longNote));

  setUp(() => summarizeNote = MockSummarizeNote());

  SummaryCubit build() =>
      SummaryCubit(summarizeNote: summarizeNote, clock: () => now);

  final summarized = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'TCP',
    content: 'a' * 200,
    summary: 'Old A\nOld B\nOld C',
    summaryUpdatedAt: DateTime.utc(2026, 12, 2),
    updatedAt: DateTime.utc(2026, 12, 3),
  );

  test('starts idle', () {
    expect(build().state, const SummaryState());
  });

  group('open', () {
    blocTest<SummaryCubit, SummaryState>(
      'shows the saved summary with its date and the changed flag '
      '(AC4, AC5)',
      build: build,
      act: (cubit) => cubit.open(summarized),
      expect: () => [
        SummaryState(
          status: SummaryStatus.success,
          summary: 'Old A\nOld B\nOld C',
          summaryUpdatedAt: DateTime.utc(2026, 12, 2),
          noteChanged: true,
        ),
      ],
    );

    blocTest<SummaryCubit, SummaryState>(
      'stays idle for a note without a summary (AC1: nothing generated)',
      build: build,
      act: (cubit) => cubit.open(longNote),
      expect: () => const <SummaryState>[],
      verify: (_) => verifyZeroInteractions(summarizeNote),
    );
  });

  group('generate', () {
    blocTest<SummaryCubit, SummaryState>(
      'emits [loading, success] with the new summary and date (AC3)',
      setUp: () =>
          when(() => summarizeNote(any())).thenAnswer((_) async => 'A\nB\nC'),
      build: build,
      act: (cubit) async {
        cubit.open(longNote);
        await cubit.generate();
      },
      expect: () => [
        const SummaryState(status: SummaryStatus.loading),
        SummaryState(
          status: SummaryStatus.success,
          summary: 'A\nB\nC',
          summaryUpdatedAt: now,
        ),
      ],
      verify: (_) => verify(() => summarizeNote(longNote)).called(1),
    );

    blocTest<SummaryCubit, SummaryState>(
      'emits [loading, failure] with the message on AiFailure (AC11)',
      setUp: () => when(() => summarizeNote(any())).thenThrow(aiError),
      build: build,
      act: (cubit) async {
        cubit.open(longNote);
        await cubit.generate();
      },
      expect: () => [
        const SummaryState(status: SummaryStatus.loading),
        const SummaryState(
          status: SummaryStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      ],
    );

    blocTest<SummaryCubit, SummaryState>(
      'regenerating clears the "note changed" banner (AC5)',
      setUp: () =>
          when(() => summarizeNote(any())).thenAnswer((_) async => 'A\nB\nC'),
      build: build,
      act: (cubit) async {
        cubit.open(summarized);
        await cubit.generate();
      },
      skip: 1,
      expect: () => [
        isA<SummaryState>()
            .having((s) => s.status, 'status', SummaryStatus.loading)
            .having((s) => s.summary, 'keeps the old summary', isNotNull),
        SummaryState(
          status: SummaryStatus.success,
          summary: 'A\nB\nC',
          summaryUpdatedAt: now,
        ),
      ],
    );

    blocTest<SummaryCubit, SummaryState>(
      'does nothing before open',
      build: build,
      act: (cubit) => cubit.generate(),
      expect: () => const <SummaryState>[],
    );

    test('does not emit after close (spec § 7)', () async {
      final pending = Completer<String>();
      when(() => summarizeNote(any())).thenAnswer((_) => pending.future);
      final cubit = build()..open(longNote);
      final states = <SummaryState>[];
      final sub = cubit.stream.listen(states.add);

      final generating = cubit.generate();
      await cubit.close();
      pending.complete('A\nB\nC');

      await expectLater(generating, completes);
      await sub.cancel();
      expect(states, [const SummaryState(status: SummaryStatus.loading)]);
    });

    test('does not emit after close when it fails', () async {
      final pending = Completer<String>();
      when(() => summarizeNote(any())).thenAnswer((_) => pending.future);
      final cubit = build()..open(longNote);

      final generating = cubit.generate();
      await cubit.close();
      pending.completeError(aiError);

      await expectLater(generating, completes);
    });
  });

  test('bullets splits the summary into lines', () {
    const state = SummaryState(summary: 'A\nB\n\nC');

    expect(state.bullets, ['A', 'B', 'C']);
  });
}
