import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/note.dart';

/// Firestore shape of `users/{uid}/subjects/{subjectId}/notes/{noteId}`
/// (docs/architecture.md § 8). The id is the document id.
class NoteModel {
  const NoteModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.summaryUpdatedAt,
    this.updatedAt,
  });

  factory NoteModel.fromMap(
    String id, {
    required String subjectId,
    required Map<String, dynamic> map,
  }) {
    return NoteModel(
      id: id,
      subjectId: subjectId,
      title: map[titleField] as String? ?? '',
      content: map[contentField] as String? ?? '',
      summary: map[summaryField] as String?,
      summaryUpdatedAt: (map[summaryUpdatedAtField] as Timestamp?)?.toDate(),
      updatedAt: (map[updatedAtField] as Timestamp?)?.toDate(),
    );
  }

  static const String collection = 'notes';
  static const String titleField = 'title';
  static const String contentField = 'content';
  static const String summaryField = 'summary';
  static const String summaryUpdatedAtField = 'summaryUpdatedAt';
  static const String createdAtField = 'createdAt';
  static const String updatedAtField = 'updatedAt';

  final String id;
  final String subjectId;
  final String title;
  final String content;
  final String? summary;
  final DateTime? summaryUpdatedAt;

  /// Null while the server timestamp of a write is pending.
  final DateTime? updatedAt;

  /// Map written when the note is created. `summary` is set later by F3.
  Map<String, dynamic> toMap() => {
    titleField: title,
    contentField: content,
    createdAtField: FieldValue.serverTimestamp(),
    updatedAtField: FieldValue.serverTimestamp(),
  };

  /// Partial map for an edit (AC10: sets `updatedAt`).
  static Map<String, dynamic> updateMap({
    required String title,
    required String content,
  }) => {
    titleField: title,
    contentField: content,
    updatedAtField: FieldValue.serverTimestamp(),
  };

  /// Partial map for a new AI summary (F3 AC3). Leaves `updatedAt` alone, so
  /// the note keeps its place in the list and AC5 can compare the two dates.
  static Map<String, dynamic> summaryMap(String summary) => {
    summaryField: summary,
    summaryUpdatedAtField: FieldValue.serverTimestamp(),
  };

  Note toEntity() => Note(
    id: id,
    subjectId: subjectId,
    title: title,
    content: content,
    summary: summary,
    summaryUpdatedAt: summaryUpdatedAt,
    updatedAt: updatedAt,
  );
}
