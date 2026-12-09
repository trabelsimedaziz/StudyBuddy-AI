import 'package:equatable/equatable.dart';

enum SummaryStatus { initial, loading, success, failure }

class SummaryState extends Equatable {
  const SummaryState({
    this.status = SummaryStatus.initial,
    this.summary,
    this.summaryUpdatedAt,
    this.noteChanged = false,
    this.errorMessage,
  });

  final SummaryStatus status;

  /// One bullet per line. Kept while regenerating.
  final String? summary;

  /// Null while the saved summary's server timestamp is pending.
  final DateTime? summaryUpdatedAt;

  /// The note was edited after [summary] (AC5).
  final bool noteChanged;
  final String? errorMessage;

  List<String> get bullets => [
    for (final line in (summary ?? '').split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];

  @override
  List<Object?> get props => [
    status,
    summary,
    summaryUpdatedAt,
    noteChanged,
    errorMessage,
  ];
}
