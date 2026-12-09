import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/data/parsers/study_ai_parser.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';

void main() {
  final throwsAiFailure = throwsA(isA<AiFailure>());

  group('parseQuiz', () {
    Map<String, Object?> question({
      Object? text = 'What is TCP?',
      Object? options = const ['A', 'B', 'C', 'D'],
      Object? correctIndex = 2,
      Object? explanation = 'It is a transport protocol.',
    }) => {
      'question': text,
      'options': options,
      'correctIndex': correctIndex,
      'explanation': explanation,
    };

    String quiz(List<Map<String, Object?>> questions) =>
        jsonEncode({'questions': questions});

    String fiveWith(Map<String, Object?> last) =>
        quiz([for (var i = 0; i < 4; i++) question(), last]);

    test('valid JSON gives 5 QuizQuestions with every field', () {
      final questions = StudyAiParser.parseQuiz(fiveWith(question()));

      expect(questions, hasLength(5));
      expect(
        questions.first,
        const QuizQuestion(
          question: 'What is TCP?',
          options: ['A', 'B', 'C', 'D'],
          correctIndex: 2,
          explanation: 'It is a transport protocol.',
        ),
      );
    });

    test('trims surrounding whitespace', () {
      final questions = StudyAiParser.parseQuiz(
        fiveWith(
          question(
            text: '  Why?  ',
            options: [' A ', 'B', 'C', 'D'],
            explanation: ' So. ',
          ),
        ),
      );

      expect(questions.last.question, 'Why?');
      expect(questions.last.options.first, 'A');
      expect(questions.last.explanation, 'So.');
    });

    final invalid = <String, String?>{
      'null text': null,
      'empty text': '',
      'text that is not JSON': 'Here is your quiz!',
      'a JSON list at the top level': '[]',
      'missing "questions"': jsonEncode({'items': []}),
      '"questions" that is not a list': jsonEncode({'questions': 'five'}),
      '4 questions': quiz([for (var i = 0; i < 4; i++) question()]),
      '6 questions': quiz([for (var i = 0; i < 6; i++) question()]),
      'a question that is not an object': jsonEncode({
        'questions': [for (var i = 0; i < 4; i++) question(), 'Q5'],
      }),
      '3 options': fiveWith(question(options: ['A', 'B', 'C'])),
      '5 options': fiveWith(question(options: ['A', 'B', 'C', 'D', 'E'])),
      'an option that is not a string': fiveWith(
        question(options: ['A', 'B', 'C', 4]),
      ),
      'an empty option': fiveWith(question(options: ['A', 'B', ' ', 'D'])),
      'correctIndex -1': fiveWith(question(correctIndex: -1)),
      'correctIndex 4': fiveWith(question(correctIndex: 4)),
      'correctIndex as a string': fiveWith(question(correctIndex: '1')),
      'correctIndex 1.5': fiveWith(question(correctIndex: 1.5)),
      'a missing correctIndex': fiveWith(question(correctIndex: null)),
      'an empty question': fiveWith(question(text: '')),
      'an empty explanation': fiveWith(question(explanation: '  ')),
      'a missing explanation': fiveWith(question(explanation: null)),
    };

    for (final MapEntry(key: name, value: text) in invalid.entries) {
      test('throws AiFailure for $name (no partial quiz)', () {
        expect(() => StudyAiParser.parseQuiz(text), throwsAiFailure);
      });
    }

    test('the failure message is the generic AC11 text', () {
      expect(
        () => StudyAiParser.parseQuiz('not json'),
        throwsA(
          isA<AiFailure>().having(
            (f) => f.message,
            'message',
            "AI couldn't generate this. Try again.",
          ),
        ),
      );
    });
  });

  group('parseFlashcards', () {
    Map<String, Object?> card({
      Object? front = 'TCP',
      Object? back = 'A reliable transport protocol.',
    }) => {'front': front, 'back': back};

    String cards(List<Map<String, Object?>> list) =>
        jsonEncode({'cards': list});

    String eightWith(Map<String, Object?> last) =>
        cards([for (var i = 0; i < 7; i++) card(), last]);

    test('valid JSON gives 8 Flashcards', () {
      final result = StudyAiParser.parseFlashcards(eightWith(card()));

      expect(result, hasLength(8));
      expect(
        result.first,
        const Flashcard(front: 'TCP', back: 'A reliable transport protocol.'),
      );
    });

    test('caps a back over 30 words instead of failing (AC9)', () {
      final longBack = List.generate(35, (i) => 'w$i').join(' ');

      final result = StudyAiParser.parseFlashcards(
        eightWith(card(back: longBack)),
      );

      final words = result.last.back.replaceAll('…', '').split(' ');
      expect(words, hasLength(30));
      expect(words.last, 'w29');
      expect(result.last.back, endsWith('…'));
    });

    test('keeps a back of exactly 30 words unchanged', () {
      final back = List.generate(30, (i) => 'w$i').join(' ');

      final result = StudyAiParser.parseFlashcards(eightWith(card(back: back)));

      expect(result.last.back, back);
    });

    final invalid = <String, String?>{
      'null text': null,
      'text that is not JSON': '{cards: oops',
      'missing "cards"': jsonEncode({'flashcards': []}),
      '7 cards': cards([for (var i = 0; i < 7; i++) card()]),
      '9 cards': cards([for (var i = 0; i < 9; i++) card()]),
      'an empty front': eightWith(card(front: ' ')),
      'an empty back': eightWith(card(back: '')),
      'a missing back': eightWith(card(back: null)),
      'a front that is not a string': eightWith(card(front: 7)),
    };

    for (final MapEntry(key: name, value: text) in invalid.entries) {
      test('throws AiFailure for $name', () {
        expect(() => StudyAiParser.parseFlashcards(text), throwsAiFailure);
      });
    }
  });

  group('parseSummary', () {
    String summary(Object? bullets) => jsonEncode({'bullets': bullets});

    test('joins 3 to 6 bullets with newlines (AC3)', () {
      expect(StudyAiParser.parseSummary(summary(['A', 'B', 'C'])), 'A\nB\nC');
      expect(
        StudyAiParser.parseSummary(summary(['1', '2', '3', '4', '5', '6'])),
        '1\n2\n3\n4\n5\n6',
      );
    });

    test('strips bullet markers and line breaks inside a bullet', () {
      expect(
        StudyAiParser.parseSummary(summary(['- A', '• B\nmore', '* C '])),
        'A\nB more\nC',
      );
    });

    final invalid = <String, String?>{
      'null text': null,
      'text that is not JSON': 'Summary: ...',
      'missing "bullets"': jsonEncode({'summary': 'A'}),
      '2 bullets': summary(['A', 'B']),
      '7 bullets': summary(['1', '2', '3', '4', '5', '6', '7']),
      'an empty bullet': summary(['A', ' ', 'C']),
      'a bullet that is not a string': summary(['A', 'B', 3]),
    };

    for (final MapEntry(key: name, value: text) in invalid.entries) {
      test('throws AiFailure for $name', () {
        expect(() => StudyAiParser.parseSummary(text), throwsAiFailure);
      });
    }
  });
}
