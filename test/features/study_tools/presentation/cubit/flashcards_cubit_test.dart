import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';

import '../../../../helpers/f3_mocks.dart';

void main() {
  late MockGenerateFlashcards generateFlashcards;
  late List<Flashcard> cards;

  const aiError = AiFailure("AI couldn't generate this. Try again.");

  setUpAll(() => registerFallbackValue(longNote));

  setUp(() {
    generateFlashcards = MockGenerateFlashcards();
    cards = eightCards();
  });

  FlashcardsCubit build() =>
      FlashcardsCubit(generateFlashcards: generateFlashcards)..open(longNote);

  FlashcardsState showing([int index = 0]) => FlashcardsState(
    status: FlashcardsStatus.success,
    cards: cards,
    currentIndex: index,
  );

  test('starts idle', () {
    expect(build().state, const FlashcardsState());
  });

  blocTest<FlashcardsCubit, FlashcardsState>(
    'generate emits [loading, success] with 8 cards (AC9)',
    setUp: () =>
        when(() => generateFlashcards(any())).thenAnswer((_) async => cards),
    build: build,
    act: (cubit) => cubit.generate(),
    expect: () => [
      const FlashcardsState(status: FlashcardsStatus.loading),
      showing(),
    ],
    verify: (_) => verify(() => generateFlashcards(longNote)).called(1),
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'generate emits [loading, failure] on AiFailure (AC11)',
    setUp: () => when(() => generateFlashcards(any())).thenThrow(aiError),
    build: build,
    act: (cubit) => cubit.generate(),
    expect: () => [
      const FlashcardsState(status: FlashcardsStatus.loading),
      const FlashcardsState(
        status: FlashcardsStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );

  test('does not emit after close (spec § 7)', () async {
    final pending = Completer<List<Flashcard>>();
    when(() => generateFlashcards(any())).thenAnswer((_) => pending.future);
    final cubit = build();

    final generating = cubit.generate();
    await cubit.close();
    pending.complete(cards);

    await expectLater(generating, completes);
  });

  group('goTo (AC10)', () {
    blocTest<FlashcardsCubit, FlashcardsState>(
      'moves to another card',
      build: build,
      seed: showing,
      act: (cubit) => cubit.goTo(2),
      expect: () => [showing(2)],
    );

    blocTest<FlashcardsCubit, FlashcardsState>(
      'ignores an index outside the deck',
      build: build,
      seed: showing,
      act: (cubit) => cubit
        ..goTo(-1)
        ..goTo(8),
      expect: () => const <FlashcardsState>[],
    );
  });
}
