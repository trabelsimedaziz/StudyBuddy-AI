import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/subject.dart';
import '../../domain/entities/subject_palette.dart';

/// Firestore shape of `users/{uid}/subjects/{subjectId}`
/// (docs/architecture.md § 8). The id is the document id.
class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.name,
    required this.colorValue,
    this.createdAt,
  });

  factory SubjectModel.fromMap(String id, Map<String, dynamic> map) {
    return SubjectModel(
      id: id,
      name: map[nameField] as String? ?? '',
      colorValue:
          (map[colorValueField] as num?)?.toInt() ??
          SubjectPalette.colors.first,
      createdAt: (map[createdAtField] as Timestamp?)?.toDate(),
    );
  }

  static const String collection = 'subjects';
  static const String nameField = 'name';
  static const String colorValueField = 'colorValue';
  static const String createdAtField = 'createdAt';

  final String id;
  final String name;
  final int colorValue;

  /// Null while the server timestamp of a new subject is pending.
  final DateTime? createdAt;

  /// Map written when the subject is created.
  Map<String, dynamic> toMap() => {
    nameField: name,
    colorValueField: colorValue,
    createdAtField: FieldValue.serverTimestamp(),
  };

  /// Partial map for a rename.
  static Map<String, dynamic> renameMap(String name) => {nameField: name};

  Subject toEntity() =>
      Subject(id: id, name: name, colorValue: colorValue, createdAt: createdAt);
}
