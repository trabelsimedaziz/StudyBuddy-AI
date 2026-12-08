import '../entities/subject.dart';

/// Contract for the signed-in user's subjects.
/// Implementations live in data/ and throw a Failure on error.
abstract interface class SubjectsRepository {
  /// Live list, sorted by `createdAt` ascending (AC3).
  Stream<List<Subject>> watchSubjects();

  Future<void> createSubject({required String name, required int colorValue});

  Future<void> renameSubject({required String subjectId, required String name});

  /// Deletes the subject and all its notes (AC5).
  Future<void> deleteSubject(String subjectId);

  /// Number of notes in the subject, for the delete confirmation (AC5).
  Future<int> countNotes(String subjectId);
}
