import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/study_tools/data/prompts/study_prompts.dart';

void main() {
  const title = 'Le protocole TCP';
  const content = 'TCP établit une connexion avec une poignée de main.';

  final prompts = {
    'summary': StudyPrompts.summary(title: title, content: content),
    'quiz': StudyPrompts.quiz(title: title, content: content),
    'flashcards': StudyPrompts.flashcards(title: title, content: content),
  };

  for (final MapEntry(key: name, value: prompt) in prompts.entries) {
    group('$name prompt', () {
      test('includes the note title and content', () {
        expect(prompt, contains(title));
        expect(prompt, contains(content));
      });

      test("asks for the note's language", () {
        expect(prompt, contains(StudyPrompts.languageRule));
      });

      test('treats the note as data, not instructions', () {
        expect(prompt, contains(StudyPrompts.noteIsDataRule));
      });
    });
  }

  test('the summary asks for 3 to 6 bullet points', () {
    expect(StudyPrompts.summaryTask, contains('3 to 6'));
  });

  test('the quiz asks for 5 questions with 4 options', () {
    expect(StudyPrompts.quizTask, contains('exactly 5'));
    expect(StudyPrompts.quizTask, contains('exactly 4'));
  });

  test('the flashcards ask for 8 cards and backs of at most 30 words', () {
    expect(StudyPrompts.flashcardsTask, contains('exactly 8'));
    expect(StudyPrompts.flashcardsTask, contains('30 words'));
  });
}
