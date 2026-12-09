import '../../../notes/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../entities/quiz_question.dart';

/// Generates study material from a note with AI. Implementations send only
/// the note's title and content (AC12) and throw an `AiFailure` on error or
/// invalid output.
abstract interface class StudyAiRepository {
  /// 3 to 6 bullet points, one per line, in the note's language.
  Future<String> summarize(Note note);

  /// Exactly 5 questions.
  Future<List<QuizQuestion>> generateQuiz(Note note);

  /// Exactly 8 cards.
  Future<List<Flashcard>> generateFlashcards(Note note);
}
