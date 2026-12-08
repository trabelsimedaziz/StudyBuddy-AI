import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/create_note.dart';
import '../../domain/usecases/delete_note.dart';
import '../../domain/usecases/get_note.dart';
import '../../domain/usecases/update_note.dart';
import 'note_editor_state.dart';

class NoteEditorCubit extends Cubit<NoteEditorState> {
  /// Starts in `loading` so that `ready` always arrives as a state change.
  NoteEditorCubit({
    required this._getNote,
    required this._createNote,
    required this._updateNote,
    required this._deleteNote,
  }) : super(const NoteEditorState(status: NoteEditorStatus.loading));

  final GetNote _getNote;
  final CreateNote _createNote;
  final UpdateNote _updateNote;
  final DeleteNote _deleteNote;

  late String _subjectId;
  String? _noteId;

  /// Opens a new note when [noteId] is null, otherwise fetches it.
  Future<void> open({required String subjectId, String? noteId}) async {
    _subjectId = subjectId;
    _noteId = noteId;
    if (noteId == null) {
      emit(const NoteEditorState());
      return;
    }
    // Already loading on first open; Retry comes from loadFailure.
    if (state.status != NoteEditorStatus.loading) {
      emit(const NoteEditorState(status: NoteEditorStatus.loading));
    }
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(NoteEditorState(note: note));
    } on NotFoundFailure catch (failure) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.notFound,
          errorMessage: failure.message,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.loadFailure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<void> retry() => open(subjectId: _subjectId, noteId: _noteId);

  /// Creates or updates the note (AC10).
  Future<void> save({required String title, required String content}) async {
    if (_isBusy) return;
    final note = state.note;
    emit(NoteEditorState(status: NoteEditorStatus.saving, note: note));
    try {
      if (note == null) {
        await _createNote(
          subjectId: _subjectId,
          title: title,
          content: content,
        );
      } else {
        await _updateNote(
          subjectId: _subjectId,
          noteId: note.id,
          title: title,
          content: content,
        );
      }
      if (isClosed) return;
      emit(NoteEditorState(status: NoteEditorStatus.saved, note: note));
    } on Failure catch (failure) {
      _emitActionFailure(failure.message);
    }
  }

  /// Deletes the note being edited (AC13).
  Future<void> delete() async {
    final note = state.note;
    if (_isBusy || note == null) return;
    emit(NoteEditorState(status: NoteEditorStatus.deleting, note: note));
    try {
      await _deleteNote(subjectId: _subjectId, noteId: note.id);
      if (isClosed) return;
      emit(NoteEditorState(status: NoteEditorStatus.deleted, note: note));
    } on Failure catch (failure) {
      _emitActionFailure(failure.message);
    }
  }

  bool get _isBusy =>
      state.status == NoteEditorStatus.saving ||
      state.status == NoteEditorStatus.deleting;

  void _emitActionFailure(String message) {
    if (isClosed) return;
    emit(
      NoteEditorState(
        status: NoteEditorStatus.actionFailure,
        note: state.note,
        errorMessage: message,
      ),
    );
  }
}
