import 'package:equatable/equatable.dart';

import '../../domain/entities/note.dart';

enum NoteEditorStatus {
  /// Fetching an existing note.
  loading,

  /// The note could not be fetched (shown with Retry).
  loadFailure,

  /// The note no longer exists (spec § 7).
  notFound,

  /// Editing.
  ready,
  saving,
  saved,
  deleting,
  deleted,

  /// A save or delete failed (snackbar); editing continues.
  actionFailure,
}

class NoteEditorState extends Equatable {
  const NoteEditorState({
    this.status = NoteEditorStatus.ready,
    this.note,
    this.errorMessage,
  });

  final NoteEditorStatus status;

  /// The note being edited; null for a new note.
  final Note? note;
  final String? errorMessage;

  bool get isNew => note == null;

  @override
  List<Object?> get props => [status, note, errorMessage];
}
