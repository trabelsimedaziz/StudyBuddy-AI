import 'package:equatable/equatable.dart';

class Note extends Equatable {
  const Note({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.summaryUpdatedAt,
    this.updatedAt,
  });

  final String id;
  final String subjectId;
  final String title;
  final String content;

  /// AI summary, set by F3.1.
  final String? summary;

  /// When [summary] was generated; null without one, or while its server
  /// timestamp is still pending.
  final DateTime? summaryUpdatedAt;

  /// Null while a new write's server timestamp is still pending.
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    id,
    subjectId,
    title,
    content,
    summary,
    summaryUpdatedAt,
    updatedAt,
  ];
}
