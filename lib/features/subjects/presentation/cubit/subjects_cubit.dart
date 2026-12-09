import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/subject.dart';
import '../../domain/usecases/count_subject_notes.dart';
import '../../domain/usecases/create_subject.dart';
import '../../domain/usecases/delete_subject.dart';
import '../../domain/usecases/rename_subject.dart';
import '../../domain/usecases/watch_subjects.dart';
import 'subjects_state.dart';

/// The subjects list plus subject actions. The notes page reuses it for
/// its Rename/Delete menu without calling [load].
class SubjectsCubit extends Cubit<SubjectsState> {
  SubjectsCubit({
    required this._watchSubjects,
    required this._createSubject,
    required this._renameSubject,
    required this._deleteSubject,
    required this._countSubjectNotes,
  }) : super(const SubjectsState());

  final WatchSubjects _watchSubjects;
  final CreateSubject _createSubject;
  final RenameSubject _renameSubject;
  final DeleteSubject _deleteSubject;
  final CountSubjectNotes _countSubjectNotes;

  StreamSubscription<List<Subject>>? _subscription;

  /// Starts (or restarts, for Retry) the live list (AC2).
  Future<void> load() async {
    await _subscription?.cancel();
    emit(state.copyWith(status: SubjectsStatus.loading));
    _subscription = _watchSubjects().listen(
      (subjects) => emit(
        SubjectsState(status: SubjectsStatus.success, subjects: subjects),
      ),
      onError: (Object error) => emit(
        state.copyWith(
          status: SubjectsStatus.failure,
          errorMessage: _messageOf(error),
        ),
      ),
    );
  }

  Future<bool> create({required String name, required int colorValue}) =>
      _run(() => _createSubject(name: name, colorValue: colorValue));

  Future<bool> rename({required String subjectId, required String name}) =>
      _run(() => _renameSubject(subjectId: subjectId, name: name));

  Future<bool> delete(String subjectId) =>
      _run(() => _deleteSubject(subjectId));

  /// Note count for the delete confirmation (AC5), or null on error.
  Future<int?> countNotes(String subjectId) async {
    try {
      return await _countSubjectNotes(subjectId);
    } on Failure catch (failure) {
      _emitActionError(failure.message);
      return null;
    }
  }

  Future<bool> _run(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on Failure catch (failure) {
      _emitActionError(failure.message);
      return false;
    }
  }

  void _emitActionError(String message) {
    if (isClosed) return;
    // A Cubit skips a state equal to the current one: clear a repeated
    // error first so the same message is shown again.
    if (state.actionError == message) {
      emit(state.copyWith(errorMessage: state.errorMessage));
    }
    emit(
      state.copyWith(actionError: message, errorMessage: state.errorMessage),
    );
  }

  static String _messageOf(Object error) =>
      error is Failure ? error.message : 'Something went wrong. Try again.';

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
