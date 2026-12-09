import 'package:equatable/equatable.dart';

/// One multiple-choice question of an AI quiz (F3.2). Not stored in v1.
class QuizQuestion extends Equatable {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;

  /// Exactly 4 options.
  final List<String> options;

  /// Index of the one right option in [options], 0 to 3.
  final int correctIndex;

  /// One sentence shown after answering (AC7).
  final String explanation;

  @override
  List<Object?> get props => [question, options, correctIndex, explanation];
}
