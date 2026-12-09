import '../entities/note.dart';

/// Contract for the notes of one of the signed-in user's subjects.
/// Implementations live in data/ and throw a Failure on error.
abstract interface class NotesRepository {
  /// Live list, sorted by `updatedAt` descending (AC6).
  Stream<List<Note>> watchNotes(String subjectId);

  /// Throws `NotFoundFailure` when the note no longer exists.
  Future<Note> getNote({required String subjectId, required String noteId});

  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  });

  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  });

  /// Saves an AI summary (F3) without changing `updatedAt`.
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  });

  Future<void> deleteNote({required String subjectId, required String noteId});
}
