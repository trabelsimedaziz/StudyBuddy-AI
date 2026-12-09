import 'dart:convert';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/entities/quiz_question.dart';
import '../repositories/study_ai_error_mapper.dart';

/// Parses and validates the model's JSON. Anything off throws [AiFailure]:
/// a partial quiz or deck is never returned (spec § 7).
abstract final class StudyAiParser {
  static const int _minBullets = 3;
  static const int _maxBullets = 6;
  static const int _optionCount = 4;

  static final RegExp _bulletMarker = RegExp(r'^([-•*]|\d+[.)])\s+');
  static final RegExp _whitespace = RegExp(r'\s+');

  /// `{"bullets": [...]}` → 3 to 6 bullets, one per line.
  static String parseSummary(String? text) {
    final bullets = _list(_object(text)['bullets']);
    if (bullets.length < _minBullets || bullets.length > _maxBullets) {
      throw _invalid;
    }
    return [
      for (final bullet in bullets)
        _text(bullet).replaceFirst(_bulletMarker, '').replaceAll('\n', ' '),
    ].map(_nonEmpty).join('\n');
  }

  /// `{"questions": [...]}` → exactly [quizQuestionCount] questions.
  static List<QuizQuestion> parseQuiz(String? text) {
    final items = _list(_object(text)['questions']);
    if (items.length != quizQuestionCount) throw _invalid;
    return [for (final item in items) _question(item)];
  }

  /// `{"cards": [...]}` → exactly [flashcardCount] cards.
  static List<Flashcard> parseFlashcards(String? text) {
    final items = _list(_object(text)['cards']);
    if (items.length != flashcardCount) throw _invalid;
    return [
      for (final item in items)
        if (item case final Map<String, Object?> card)
          Flashcard(
            front: _text(card['front']),
            back: _capWords(_text(card['back'])),
          )
        else
          throw _invalid,
    ];
  }

  static QuizQuestion _question(Object? item) {
    if (item is! Map<String, Object?>) throw _invalid;
    final options = _list(item['options']);
    if (options.length != _optionCount) throw _invalid;
    final index = item['correctIndex'];
    if (index is! int || index < 0 || index >= _optionCount) throw _invalid;
    return QuizQuestion(
      question: _text(item['question']),
      options: [for (final option in options) _text(option)],
      correctIndex: index,
      explanation: _text(item['explanation']),
    );
  }

  /// Keeps the first [flashcardBackMaxWords] words of a longer answer
  /// rather than dropping the whole deck (AC9).
  static String _capWords(String back) {
    final words = back.split(_whitespace);
    if (words.length <= flashcardBackMaxWords) return back;
    return '${words.take(flashcardBackMaxWords).join(' ')}…';
  }

  static Map<String, Object?> _object(String? text) {
    if (text == null) throw _invalid;
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      throw _invalid;
    }
    if (decoded is! Map<String, Object?>) throw _invalid;
    return decoded;
  }

  static List<Object?> _list(Object? value) =>
      value is List<Object?> ? value : throw _invalid;

  /// A trimmed, non-empty string.
  static String _text(Object? value) =>
      value is String ? _nonEmpty(value.trim()) : throw _invalid;

  static String _nonEmpty(String value) =>
      value.trim().isEmpty ? throw _invalid : value;

  static const AiFailure _invalid = AiFailure(StudyAiMessages.generic);
}
