import '../../../../core/ai/ai_config.dart';
import '../../../notes/domain/entities/note.dart';

/// Pure-Dart rules for the AI study tools (docs/specs/ai-study-tools.md).
abstract final class StudyToolsRules {
  /// Shown under a disabled Generate button (AC2).
  static const String tooShortHint =
      'Write at least $minNoteCharsForAi characters to use AI tools';

  /// AI tools need [minNoteCharsForAi] characters, counted like the editor's
  /// counter (AC2).
  static bool canUseAi(Note note) => note.content.length >= minNoteCharsForAi;

  /// True when the note was edited after its summary (AC5). A pending
  /// `updatedAt` means the note was just edited.
  static bool isSummaryOutdated(Note note) {
    final summarizedAt = note.summaryUpdatedAt;
    if (note.summary == null || summarizedAt == null) return false;
    final updatedAt = note.updatedAt;
    return updatedAt == null || updatedAt.isAfter(summarizedAt);
  }
}
