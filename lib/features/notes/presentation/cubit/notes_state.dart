import 'package:equatable/equatable.dart';

import '../../domain/entities/note.dart';

enum NotesStatus { initial, loading, success, failure }

class NotesState extends Equatable {
  const NotesState({
    this.status = NotesStatus.initial,
    this.notes = const [],
    this.subjectName,
    this.errorMessage,
  });

  final NotesStatus status;
  final List<Note> notes;

  /// From the subjects list via navigation; null after a hot restart.
  final String? subjectName;
  final String? errorMessage;

  NotesState copyWith({
    NotesStatus? status,
    List<Note>? notes,
    String? subjectName,
    String? errorMessage,
  }) => NotesState(
    status: status ?? this.status,
    notes: notes ?? this.notes,
    subjectName: subjectName ?? this.subjectName,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [status, notes, subjectName, errorMessage];
}
