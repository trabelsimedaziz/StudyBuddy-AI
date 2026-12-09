import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/summarize_note.dart';
import '../../domain/validators/study_tools_rules.dart';
import 'summary_state.dart';

/// Summary tab (F3.1, F3.4).
class SummaryCubit extends Cubit<SummaryState> {
  SummaryCubit({required this._summarizeNote, this._clock = DateTime.now})
    : super(const SummaryState());

  final SummarizeNote _summarizeNote;

  /// Dates a new summary in this session; the saved one gets the server
  /// time.
  final DateTime Function() _clock;

  Note? _note;

  /// Shows the note's saved summary, if any (AC4). Never calls AI (AC1).
  void open(Note note) {
    _note = note;
    final summary = note.summary;
    if (summary == null || summary.trim().isEmpty) return;
    emit(
      SummaryState(
        status: SummaryStatus.success,
        summary: summary,
        summaryUpdatedAt: note.summaryUpdatedAt,
        noteChanged: StudyToolsRules.isSummaryOutdated(note),
      ),
    );
  }

  /// Generates and saves a new summary (AC3).
  Future<void> generate() async {
    final note = _note;
    if (note == null || state.status == SummaryStatus.loading) return;
    emit(
      SummaryState(
        status: SummaryStatus.loading,
        summary: state.summary,
        summaryUpdatedAt: state.summaryUpdatedAt,
        noteChanged: state.noteChanged,
      ),
    );
    try {
      final summary = await _summarizeNote(note);
      if (isClosed) return;
      emit(
        SummaryState(
          status: SummaryStatus.success,
          summary: summary,
          summaryUpdatedAt: _clock(),
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        SummaryState(
          status: SummaryStatus.failure,
          summary: state.summary,
          summaryUpdatedAt: state.summaryUpdatedAt,
          noteChanged: state.noteChanged,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
