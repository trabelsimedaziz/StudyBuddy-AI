import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../repositories/study_ai_repository.dart';
import '../validators/study_tools_rules.dart';

/// Generates 8 flashcards from a note (AC9).
class GenerateFlashcards {
  const GenerateFlashcards(this._ai);

  final StudyAiRepository _ai;

  Future<List<Flashcard>> call(Note note) async {
    if (!StudyToolsRules.canUseAi(note)) {
      throw const ValidationFailure(StudyToolsRules.tooShortHint);
    }
    return _ai.generateFlashcards(note);
  }
}
