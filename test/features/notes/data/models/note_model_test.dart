import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/data/models/note_model.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';

void main() {
  final updated = DateTime.utc(2026, 12, 2, 10);
  final summarized = DateTime.utc(2026, 12, 2, 9);

  test('fromMap reads every field; ids come from the path', () {
    final model = NoteModel.fromMap(
      'n1',
      subjectId: 's1',
      map: {
        'title': 'TCP',
        'content': 'Handshake',
        'summary': 'Short',
        'summaryUpdatedAt': Timestamp.fromDate(summarized),
        'createdAt': Timestamp.fromDate(updated),
        'updatedAt': Timestamp.fromDate(updated),
      },
    );

    expect(
      model.toEntity(),
      Note(
        id: 'n1',
        subjectId: 's1',
        title: 'TCP',
        content: 'Handshake',
        summary: 'Short',
        summaryUpdatedAt: summarized.toLocal(),
        updatedAt: updated.toLocal(),
      ),
    );
  });

  test('fromMap tolerates missing fields and a pending timestamp', () {
    final model = NoteModel.fromMap('n1', subjectId: 's1', map: {});

    expect(model.title, '');
    expect(model.content, '');
    expect(model.summary, isNull);
    expect(model.summaryUpdatedAt, isNull);
    expect(model.updatedAt, isNull);
  });

  test('toMap writes title, content and server timestamps, no summary', () {
    const model = NoteModel(
      id: 'n1',
      subjectId: 's1',
      title: 'TCP',
      content: 'Handshake',
    );

    expect(model.toMap(), {
      'title': 'TCP',
      'content': 'Handshake',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  test('updateMap sets title, content and a server updatedAt (AC10)', () {
    expect(NoteModel.updateMap(title: 'UDP', content: 'Datagrams'), {
      'title': 'UDP',
      'content': 'Datagrams',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  test('summaryMap sets the summary and a server summaryUpdatedAt, but not '
      'updatedAt (F3 AC3, AC5)', () {
    expect(NoteModel.summaryMap('A\nB\nC'), {
      'summary': 'A\nB\nC',
      'summaryUpdatedAt': FieldValue.serverTimestamp(),
    });
  });
}
