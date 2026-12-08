import '../entities/note.dart';
import '../repositories/notes_repository.dart';

class GetNote {
  const GetNote(this._repository);

  final NotesRepository _repository;

  Future<Note> call({
    required String subjectId,
    required String noteId,
  }) async => _repository.getNote(subjectId: subjectId, noteId: noteId);
}
