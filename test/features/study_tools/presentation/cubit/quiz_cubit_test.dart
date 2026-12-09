import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';

import '../../../../helpers/f3_mocks.dart';

void main() {
  late MockGenerateQuiz generateQuiz;
  late List<QuizQuestion> questions;

  const busy = AiFailure('AI is busy right now. Try again later.');

  setUpAll(() => registerFallbackValue(longNote));

  setUp(() {
    generateQuiz = MockGenerateQuiz();
    questions = fiveQuestions();
  });

  QuizCubit build() => QuizCubit(generateQuiz: generateQuiz)..open(longNote);

  void stubQuiz() =>
      when(() => generateQuiz(any())).thenAnswer((_) async => questions);

  QuizState playing({int index = 0, List<int> answers = const []}) => QuizState(
    status: QuizStatus.inProgress,
    questions: questions,
    currentIndex: index,
    answers: answers,
  );

  test('starts idle', () {
    expect(build().state, const QuizState());
  });

  group('generate (AC6)', () {
    blocTest<QuizCubit, QuizState>(
      'emits [loading, inProgress at question 1]',
      setUp: stubQuiz,
      build: build,
      act: (cubit) => cubit.generate(),
      expect: () => [const QuizState(status: QuizStatus.loading), playing()],
      verify: (_) => verify(() => generateQuiz(longNote)).called(1),
    );

    blocTest<QuizCubit, QuizState>(
      'emits [loading, failure] on AiFailure (AC11)',
      setUp: () => when(() => generateQuiz(any())).thenThrow(busy),
      build: build,
      act: (cubit) => cubit.generate(),
      expect: () => [
        const QuizState(status: QuizStatus.loading),
        const QuizState(
          status: QuizStatus.failure,
          errorMessage: 'AI is busy right now. Try again later.',
        ),
      ],
    );

    test('does not emit after close (spec § 7)', () async {
      final pending = Completer<List<QuizQuestion>>();
      when(() => generateQuiz(any())).thenAnswer((_) => pending.future);
      final cubit = build();
      final states = <QuizState>[];
      final sub = cubit.stream.listen(states.add);

      final generating = cubit.generate();
      await cubit.close();
      pending.complete(questions);

      await expectLater(generating, completes);
      await sub.cancel();
      expect(states, [const QuizState(status: QuizStatus.loading)]);
    });
  });

  group('answer (AC7)', () {
    blocTest<QuizCubit, QuizState>(
      'a right answer is recorded and scores 1',
      build: build,
      seed: playing,
      // Question 1 has its correct answer at index 0.
      act: (cubit) => cubit.answer(0),
      expect: () => [
        playing(answers: [0]),
      ],
      verify: (cubit) {
        expect(cubit.state.isCurrentCorrect, isTrue);
        expect(cubit.state.score, 1);
      },
    );

    blocTest<QuizCubit, QuizState>(
      'a wrong answer is recorded and scores 0',
      build: build,
      seed: playing,
      act: (cubit) => cubit.answer(3),
      expect: () => [
        playing(answers: [3]),
      ],
      verify: (cubit) {
        expect(cubit.state.isCurrentCorrect, isFalse);
        expect(cubit.state.score, 0);
      },
    );

    blocTest<QuizCubit, QuizState>(
      'a second answer to the same question is ignored',
      build: build,
      seed: () => playing(answers: [3]),
      act: (cubit) => cubit.answer(0),
      expect: () => const <QuizState>[],
    );

    blocTest<QuizCubit, QuizState>(
      'an option outside 0–3 is ignored',
      build: build,
      seed: playing,
      act: (cubit) => cubit.answer(4),
      expect: () => const <QuizState>[],
    );

    blocTest<QuizCubit, QuizState>(
      'is ignored when no quiz is in progress',
      build: build,
      act: (cubit) => cubit.answer(0),
      expect: () => const <QuizState>[],
    );
  });

  group('next', () {
    blocTest<QuizCubit, QuizState>(
      'moves to the next question once answered',
      build: build,
      seed: () => playing(answers: [0]),
      act: (cubit) => cubit.next(),
      expect: () => [
        playing(index: 1, answers: [0]),
      ],
    );

    blocTest<QuizCubit, QuizState>(
      'is ignored before the current question is answered',
      build: build,
      seed: playing,
      act: (cubit) => cubit.next(),
      expect: () => const <QuizState>[],
    );

    blocTest<QuizCubit, QuizState>(
      'after question 5 shows the final score (AC8)',
      build: build,
      // Right, wrong, right, wrong, right → 3 / 5.
      seed: () => playing(index: 4, answers: [0, 0, 2, 0, 0]),
      act: (cubit) => cubit.next(),
      expect: () => [
        QuizState(
          status: QuizStatus.finished,
          questions: questions,
          currentIndex: 4,
          answers: const [0, 0, 2, 0, 0],
        ),
      ],
      verify: (cubit) => expect(cubit.state.score, 3),
    );
  });

  test('a whole quiz scores every right answer (AC8)', () async {
    stubQuiz();
    final cubit = build();
    await cubit.generate();

    for (final question in questions) {
      cubit
        ..answer(question.correctIndex)
        ..next();
    }

    expect(cubit.state.status, QuizStatus.finished);
    expect(cubit.state.score, 5);
    await cubit.close();
  });

  group('after the score (AC8)', () {
    QuizState finished() => QuizState(
      status: QuizStatus.finished,
      questions: questions,
      currentIndex: 4,
      answers: const [0, 1, 2, 3, 0],
    );

    blocTest<QuizCubit, QuizState>(
      'retrySameQuiz restarts the same questions without calling AI',
      build: build,
      seed: finished,
      act: (cubit) => cubit.retrySameQuiz(),
      expect: () => [playing()],
      verify: (_) => verifyNever(() => generateQuiz(any())),
    );

    blocTest<QuizCubit, QuizState>(
      'newQuiz generates a new quiz',
      setUp: stubQuiz,
      build: build,
      seed: finished,
      act: (cubit) => cubit.newQuiz(),
      expect: () => [const QuizState(status: QuizStatus.loading), playing()],
      verify: (_) => verify(() => generateQuiz(longNote)).called(1),
    );
  });
}
