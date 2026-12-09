import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/generate_quiz.dart';
import 'quiz_state.dart';

/// Quiz tab (F3.2): one question at a time, then the score.
class QuizCubit extends Cubit<QuizState> {
  QuizCubit({required this._generateQuiz}) : super(const QuizState());

  final GenerateQuiz _generateQuiz;

  Note? _note;

  void open(Note note) => _note = note;

  /// Generates a quiz (AC6) and starts it at question 1.
  Future<void> generate() async {
    final note = _note;
    if (note == null || state.status == QuizStatus.loading) return;
    emit(const QuizState(status: QuizStatus.loading));
    try {
      final questions = await _generateQuiz(note);
      if (isClosed) return;
      emit(QuizState(status: QuizStatus.inProgress, questions: questions));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        QuizState(status: QuizStatus.failure, errorMessage: failure.message),
      );
    }
  }

  /// Records [option] for the current question, once (AC7).
  void answer(int option) {
    final question = state.current;
    if (state.status != QuizStatus.inProgress ||
        question == null ||
        state.isCurrentAnswered ||
        option < 0 ||
        option >= question.options.length) {
      return;
    }
    emit(_copy(answers: [...state.answers, option]));
  }

  /// Moves on once answered; after the last question shows the score (AC8).
  void next() {
    if (state.status != QuizStatus.inProgress || !state.isCurrentAnswered) {
      return;
    }
    emit(
      state.isLastQuestion
          ? _copy(status: QuizStatus.finished)
          : _copy(currentIndex: state.currentIndex + 1),
    );
  }

  /// Replays the same questions without calling AI (AC8).
  void retrySameQuiz() {
    if (state.questions.isEmpty) return;
    emit(QuizState(status: QuizStatus.inProgress, questions: state.questions));
  }

  /// Generates a different quiz (AC8).
  Future<void> newQuiz() => generate();

  QuizState _copy({
    QuizStatus? status,
    int? currentIndex,
    List<int>? answers,
  }) => QuizState(
    status: status ?? state.status,
    questions: state.questions,
    currentIndex: currentIndex ?? state.currentIndex,
    answers: answers ?? state.answers,
  );
}
