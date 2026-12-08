import '../repositories/notes_repository.dart';

class DeleteNote {
  const DeleteNote(this._repository);

  final NotesRepository _repository;

  Future<void> call({
    required String subjectId,
    required String noteId,
  }) async => _repository.deleteNote(subjectId: subjectId, noteId: noteId);
}
