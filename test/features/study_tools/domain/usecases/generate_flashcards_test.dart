import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';

import '../../../../helpers/f3_mocks.dart';

void main() {
  late MockStudyAiRepository ai;

  setUpAll(() => registerFallbackValue(longNote));

  setUp(() => ai = MockStudyAiRepository());

  test('returns the generated cards (AC9)', () async {
    final cards = eightCards();
    when(() => ai.generateFlashcards(any())).thenAnswer((_) async => cards);

    expect(await GenerateFlashcards(ai)(longNote), cards);
    verify(() => ai.generateFlashcards(longNote)).called(1);
  });

  test('lets AiFailure through', () {
    when(() => ai.generateFlashcards(any()))
        .thenThrow(const AiFailure('AI couldn\'t generate this. Try again.'));

    expect(GenerateFlashcards(ai)(longNote), throwsA(isA<AiFailure>()));
  });

  test('throws ValidationFailure without calling AI for a short note '
      '(AC2)', () async {
    await expectLater(
      GenerateFlashcards(ai)(shortNote),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(ai);
  });
}
