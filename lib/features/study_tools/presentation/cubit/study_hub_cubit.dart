import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/usecases/get_note.dart';
import 'study_hub_state.dart';

/// Loads the note behind the study hub (AC1), so the route works from its
/// ids alone.
class StudyHubCubit extends Cubit<StudyHubState> {
  /// Starts in `loading` so that `loaded` always arrives as a state change.
  StudyHubCubit({required this._getNote}) : super(const StudyHubState());

  final GetNote _getNote;

  late String _subjectId;
  late String _noteId;

  Future<void> open({required String subjectId, required String noteId}) async {
    _subjectId = subjectId;
    _noteId = noteId;
    // Already loading on first open; Retry comes from a failure.
    if (state.status != StudyHubStatus.loading) emit(const StudyHubState());
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(StudyHubState(status: StudyHubStatus.loaded, note: note));
    } on NotFoundFailure catch (failure) {
      if (isClosed) return;
      emit(
        StudyHubState(
          status: StudyHubStatus.notFound,
          errorMessage: failure.message,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        StudyHubState(
          status: StudyHubStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<void> retry() => open(subjectId: _subjectId, noteId: _noteId);
}
