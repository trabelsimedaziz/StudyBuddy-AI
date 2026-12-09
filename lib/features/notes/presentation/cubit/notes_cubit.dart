import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/note.dart';
import '../../domain/usecases/watch_notes.dart';
import 'notes_state.dart';

class NotesCubit extends Cubit<NotesState> {
  NotesCubit({required this._watchNotes}) : super(const NotesState());

  final WatchNotes _watchNotes;

  StreamSubscription<List<Note>>? _subscription;
  String? _subjectId;

  /// Starts the live list of [subjectId]'s notes (AC6).
  Future<void> load(String subjectId, {String? subjectName}) async {
    _subjectId = subjectId;
    await _subscription?.cancel();
    emit(state.copyWith(status: NotesStatus.loading, subjectName: subjectName));
    _subscription = _watchNotes(subjectId).listen(
      (notes) =>
          emit(state.copyWith(status: NotesStatus.success, notes: notes)),
      onError: (Object error) => emit(
        state.copyWith(
          status: NotesStatus.failure,
          errorMessage: error is Failure
              ? error.message
              : 'Something went wrong. Try again.',
        ),
      ),
    );
  }

  Future<void> retry() async {
    final subjectId = _subjectId;
    if (subjectId != null) await load(subjectId);
  }

  /// Updates the app bar title after a rename from the menu.
  void subjectRenamed(String name) =>
      emit(state.copyWith(subjectName: name, errorMessage: state.errorMessage));

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
