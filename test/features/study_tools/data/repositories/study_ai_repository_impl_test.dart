import 'dart:async';
import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/data/repositories/study_ai_repository_impl.dart';
import 'package:studybuddy/features/study_tools/data/schemas/study_schemas.dart';

void main() {
  final note = Note(
    id: 'secret-note-id',
    subjectId: 'secret-subject-id',
    title: 'TCP basics',
    content: 'TCP opens a connection with a three-way handshake. ' * 5,
    summary: 'OLD SUMMARY TEXT',
    updatedAt: DateTime.utc(2026, 12, 1),
  );

  final quizJson = jsonEncode({
    'questions': [
      for (var i = 0; i < 5; i++)
        {
          'question': 'Q$i?',
          'options': ['A', 'B', 'C', 'D'],
          'correctIndex': 1,
          'explanation': 'Because.',
        },
    ],
  });
  final cardsJson = jsonEncode({
    'cards': [
      for (var i = 0; i < 8; i++) {'front': 'F$i', 'back': 'B$i'},
    ],
  });
  final summaryJson = jsonEncode({
    'bullets': ['One', 'Two', 'Three'],
  });

  late List<(String, Schema)> calls;
  late String? reply;
  late Object? error;
  late StudyAiRepositoryImpl repository;

  setUp(() {
    calls = [];
    reply = null;
    error = null;
    repository = StudyAiRepositoryImpl(
      generateJson: (prompt, schema) async {
        calls.add((prompt, schema));
        if (error case final e?) throw e;
        return reply;
      },
    );
  });

  Matcher failureWith(String message) =>
      throwsA(isA<AiFailure>().having((f) => f.message, 'message', message));

  const busy = 'AI is busy right now. Try again later.';
  const generic = "AI couldn't generate this. Try again.";

  group('summarize', () {
    test('returns the parsed summary, using the summary schema', () async {
      reply = summaryJson;

      expect(await repository.summarize(note), 'One\nTwo\nThree');
      expect(calls.single.$2, same(StudySchemas.summary));
    });
  });

  group('generateQuiz', () {
    test('returns 5 parsed questions, using the quiz schema', () async {
      reply = quizJson;

      final questions = await repository.generateQuiz(note);

      expect(questions, hasLength(5));
      expect(questions.first.correctIndex, 1);
      expect(calls.single.$2, same(StudySchemas.quiz));
    });

    test('throws AiFailure for a malformed response', () {
      reply = '{"questions": []}';

      expect(repository.generateQuiz(note), failureWith(generic));
    });

    test('throws AiFailure when the response has no text', () {
      reply = null;

      expect(repository.generateQuiz(note), failureWith(generic));
    });
  });

  group('generateFlashcards', () {
    test('returns 8 parsed cards, using the flashcards schema', () async {
      reply = cardsJson;

      expect(await repository.generateFlashcards(note), hasLength(8));
      expect(calls.single.$2, same(StudySchemas.flashcards));
    });
  });

  group('sends only the note title and content (AC12)', () {
    final requests = <String, Future<Object?> Function(StudyAiRepositoryImpl)>{
      'summarize': (r) => r.summarize(note),
      'generateQuiz': (r) => r.generateQuiz(note),
      'generateFlashcards': (r) => r.generateFlashcards(note),
    };

    for (final MapEntry(key: name, value: request) in requests.entries) {
      test(name, () async {
        reply = switch (name) {
          'summarize' => summaryJson,
          'generateQuiz' => quizJson,
          _ => cardsJson,
        };

        await request(repository);

        final prompt = calls.single.$1;
        expect(prompt, contains(note.title));
        expect(prompt, contains(note.content));
        expect(prompt, isNot(contains('secret-note-id')));
        expect(prompt, isNot(contains('secret-subject-id')));
        expect(prompt, isNot(contains('OLD SUMMARY TEXT')));
      });
    }
  });

  group('maps errors to AiFailure (AC11, spec § 7)', () {
    final cases = <String, (Object, String)>{
      'QuotaExceeded → busy': (QuotaExceeded('quota'), busy),
      'ServerException (e.g. model not found) → generic': (
        ServerException('models/x is not found for API version v1beta'),
        generic,
      ),
      '503 overloaded → busy': (
        FirebaseAIException(
          'Server Error [503]: {"error":{"status":"UNAVAILABLE"}}',
        ),
        busy,
      ),
      '500 → generic': (
        FirebaseAIException('Server Error [500]: internal'),
        generic,
      ),
      'other FirebaseAIException → generic': (
        FirebaseAIException('app check'),
        generic,
      ),
      'InvalidApiKey → generic': (InvalidApiKey('bad key'), generic),
      'FirebaseAISdkException → generic': (
        FirebaseAISdkException('parse'),
        generic,
      ),
      'a network error → generic': (
        const SocketLikeException('Failed host lookup'),
        generic,
      ),
      'a timeout → generic': (TimeoutException('slow'), generic),
    };

    for (final MapEntry(key: name, value: (thrown, message)) in cases.entries) {
      test(name, () {
        error = thrown;

        expect(repository.generateQuiz(note), failureWith(message));
      });
    }
  });
}

/// Stands in for `SocketException` / `ClientException` without dart:io.
class SocketLikeException implements Exception {
  const SocketLikeException(this.message);

  final String message;
}
