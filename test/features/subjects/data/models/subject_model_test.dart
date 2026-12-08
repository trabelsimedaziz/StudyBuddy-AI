import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/subjects/data/models/subject_model.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject_palette.dart';

void main() {
  final created = DateTime.utc(2026, 12, 1, 9);

  test('fromMap reads name, color and createdAt; id is the doc id', () {
    final model = SubjectModel.fromMap('s1', {
      'name': 'Networks',
      'colorValue': 0xFF009688,
      'createdAt': Timestamp.fromDate(created),
    });

    expect(
      model.toEntity(),
      Subject(
        id: 's1',
        name: 'Networks',
        colorValue: 0xFF009688,
        createdAt: created.toLocal(),
      ),
    );
  });

  test('fromMap tolerates missing fields and a pending timestamp', () {
    final model = SubjectModel.fromMap('s1', {'createdAt': null});

    expect(model.name, '');
    expect(model.colorValue, SubjectPalette.colors.first);
    expect(model.createdAt, isNull);
  });

  test('toMap writes name, color and a server createdAt, not the id', () {
    const model = SubjectModel(id: 's1', name: 'Networks', colorValue: 1);

    expect(model.toMap(), {
      'name': 'Networks',
      'colorValue': 1,
      'createdAt': FieldValue.serverTimestamp(),
    });
  });

  test('renameMap holds only the name', () {
    expect(SubjectModel.renameMap('Algebra'), {'name': 'Algebra'});
  });
}
