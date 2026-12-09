import 'package:equatable/equatable.dart';

import '../../domain/entities/quiz_question.dart';

enum QuizStatus { initial, loading, inProgress, finished, failure }

class QuizState extends Equatable {
  const QuizState({
    this.status = QuizStatus.initial,
    this.questions = const [],
    this.currentIndex = 0,
    this.answers = const [],
    this.errorMessage,
  });

  final QuizStatus status;
  final List<QuizQuestion> questions;

  /// Index of the question on screen.
  final int currentIndex;

  /// Chosen option per answered question, in order.
  final List<int> answers;
  final String? errorMessage;

  QuizQuestion? get current =>
      currentIndex < questions.length ? questions[currentIndex] : null;

  /// The option chosen for the current question, or null before answering.
  int? get currentAnswer =>
      currentIndex < answers.length ? answers[currentIndex] : null;

  bool get isCurrentAnswered => currentAnswer != null;

  bool get isCurrentCorrect =>
      currentAnswer != null && currentAnswer == current?.correctIndex;

  bool get isLastQuestion => currentIndex == questions.length - 1;

  int get score => [
    for (var i = 0; i < answers.length && i < questions.length; i++)
      if (answers[i] == questions[i].correctIndex) i,
  ].length;

  @override
  List<Object?> get props => [
    status,
    questions,
    currentIndex,
    answers,
    errorMessage,
  ];
}
