import '../../../../core/error/failure.dart';
import '../repositories/notes_repository.dart';
import '../validators/note_validators.dart';

class CreateNote {
  const CreateNote(this._repository);

  final NotesRepository _repository;

  Future<void> call({
    required String subjectId,
    required String title,
    required String content,
  }) async {
    final titleError = NoteValidators.validateTitle(title);
    if (titleError != null) throw ValidationFailure(titleError);
    final contentError = NoteValidators.validateContent(content);
    if (contentError != null) throw ValidationFailure(contentError);

    return _repository.createNote(
      subjectId: subjectId,
      title: title.trim(),
      content: content,
    );
  }
}
