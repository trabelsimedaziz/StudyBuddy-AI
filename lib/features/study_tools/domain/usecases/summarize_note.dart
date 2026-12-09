import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../../notes/domain/repositories/notes_repository.dart';
import '../repositories/study_ai_repository.dart';
import '../validators/study_tools_rules.dart';

/// Summarizes a note and saves the summary on it (AC3).
class SummarizeNote {
  const SummarizeNote(this._ai, this._notes);

  final StudyAiRepository _ai;
  final NotesRepository _notes;

  Future<String> call(Note note) async {
    if (!StudyToolsRules.canUseAi(note)) {
      throw const ValidationFailure(StudyToolsRules.tooShortHint);
    }
    final summary = await _ai.summarize(note);
    await _notes.updateSummary(
      subjectId: note.subjectId,
      noteId: note.id,
      summary: summary,
    );
    return summary;
  }
}
