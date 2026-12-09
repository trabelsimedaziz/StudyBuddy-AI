import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;

import '../../../../core/ai/ai_config.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/repositories/study_ai_repository.dart';
import '../parsers/study_ai_parser.dart';
import '../prompts/study_prompts.dart';
import '../schemas/study_schemas.dart';
import 'study_ai_error_mapper.dart';

/// Sends [prompt] with a JSON response [schema] and returns the raw text.
///
/// The seam between the repository and `GenerativeModel`, which is a final
/// class and cannot be mocked.
typedef GenerateJson = Future<String?> Function(String prompt, Schema schema);

/// Firebase AI Logic (Gemini Developer API) implementation of
/// [StudyAiRepository].
class StudyAiRepositoryImpl implements StudyAiRepository {
  StudyAiRepositoryImpl({required this._generateJson});

  /// Wires [model] with structured output: `application/json` plus the
  /// request's schema.
  factory StudyAiRepositoryImpl.fromModel(GenerativeModel model) =>
      StudyAiRepositoryImpl(
        generateJson: (prompt, schema) async {
          final response = await model.generateContent(
            [Content.text(prompt)],
            generationConfig: GenerationConfig(
              responseMimeType: 'application/json',
              responseSchema: schema,
            ),
          );
          return response.text;
        },
      );

  final GenerateJson _generateJson;

  /// A request still pending after this fails instead of spinning forever.
  static const Duration _timeout = Duration(seconds: 60);

  @override
  Future<String> summarize(Note note) => _generate(
    StudyPrompts.summary(title: note.title, content: _content(note)),
    StudySchemas.summary,
    StudyAiParser.parseSummary,
  );

  @override
  Future<List<QuizQuestion>> generateQuiz(Note note) => _generate(
    StudyPrompts.quiz(title: note.title, content: _content(note)),
    StudySchemas.quiz,
    StudyAiParser.parseQuiz,
  );

  @override
  Future<List<Flashcard>> generateFlashcards(Note note) => _generate(
    StudyPrompts.flashcards(title: note.title, content: _content(note)),
    StudySchemas.flashcards,
    StudyAiParser.parseFlashcards,
  );

  Future<T> _generate<T>(
    String prompt,
    Schema schema,
    T Function(String? text) parse,
  ) async {
    final String? text;
    try {
      text = await _generateJson(prompt, schema).timeout(_timeout);
    } on Object catch (error) {
      // Quota, model, network, App Check or SDK error: never crash (AC11).
      _logAiError(error);
      throw mapStudyAiError(error);
    }
    return parse(text);
  }

  /// Notes are capped at this length already; this only guards the quota.
  /// Debug builds only. Logs the SDK error, never the note (AGENTS.md § 6).
  static void _logAiError(Object error) {
    if (kDebugMode) debugPrint('StudyAi ${error.runtimeType}: $error');
  }

  static String _content(Note note) => note.content.length > maxNoteCharsForAi
      ? note.content.substring(0, maxNoteCharsForAi)
      : note.content;
}
