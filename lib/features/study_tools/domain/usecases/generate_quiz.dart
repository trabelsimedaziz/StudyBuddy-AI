import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../entities/quiz_question.dart';
import '../repositories/study_ai_repository.dart';
import '../validators/study_tools_rules.dart';

/// Generates a 5-question quiz from a note (AC6).
class GenerateQuiz {
  const GenerateQuiz(this._ai);

  final StudyAiRepository _ai;

  Future<List<QuizQuestion>> call(Note note) async {
    if (!StudyToolsRules.canUseAi(note)) {
      throw const ValidationFailure(StudyToolsRules.tooShortHint);
    }
    return _ai.generateQuiz(note);
  }
}
