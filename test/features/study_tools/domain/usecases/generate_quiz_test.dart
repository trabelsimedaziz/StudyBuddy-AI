import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';

import '../../../../helpers/f3_mocks.dart';

void main() {
  late MockStudyAiRepository ai;

  setUpAll(() => registerFallbackValue(longNote));

  setUp(() => ai = MockStudyAiRepository());

  test('returns the generated questions (AC6)', () async {
    final questions = fiveQuestions();
    when(() => ai.generateQuiz(any())).thenAnswer((_) async => questions);

    expect(await GenerateQuiz(ai)(longNote), questions);
    verify(() => ai.generateQuiz(longNote)).called(1);
  });

  test('lets AiFailure through', () {
    when(() => ai.generateQuiz(any()))
        .thenThrow(const AiFailure('AI is busy right now. Try again later.'));

    expect(GenerateQuiz(ai)(longNote), throwsA(isA<AiFailure>()));
  });

  test('throws ValidationFailure without calling AI for a short note '
      '(AC2)', () async {
    await expectLater(
      GenerateQuiz(ai)(shortNote),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(ai);
  });
}
