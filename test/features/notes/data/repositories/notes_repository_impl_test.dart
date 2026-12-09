import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/data/repositories/notes_repository_impl.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';

import '../../../../helpers/firestore_mocks.dart';

void main() {
  late MockFirebaseAuth auth;
  late MockFirebaseFirestore firestore;
  late MockCollectionReference notes;
  late MockDocumentReference noteDoc;
  late NotesRepositoryImpl repository;

  final updated = DateTime.utc(2026, 12, 2);

  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  setUp(() {
    auth = MockFirebaseAuth();
    firestore = MockFirebaseFirestore();
    notes = MockCollectionReference();
    noteDoc = MockDocumentReference();
    repository = NotesRepositoryImpl(auth: auth, firestore: firestore);

    final userDoc = stubSignedInUserDoc(auth: auth, firestore: firestore);
    final subjects = MockCollectionReference();
    final subjectDoc = MockDocumentReference();
    when(() => userDoc.collection('subjects')).thenReturn(subjects);
    when(() => subjects.doc('s1')).thenReturn(subjectDoc);
    when(() => subjectDoc.collection('notes')).thenReturn(notes);
    when(() => notes.doc('n1')).thenReturn(noteDoc);
  });

  void signOut() => when(() => auth.currentUser).thenReturn(null);

  group('watchNotes', () {
    late MockQuery ordered;

    setUp(() {
      ordered = MockQuery();
      when(() => notes.orderBy('updatedAt', descending: true))
          .thenReturn(ordered);
    });

    test('streams notes ordered by updatedAt descending (AC6)', () {
      when(() => ordered.snapshots()).thenAnswer(
        (_) => Stream.value(
          querySnapshotOf([
            (
              'n1',
              {
                'title': 'TCP',
                'content': 'Handshake',
                'updatedAt': Timestamp.fromDate(updated),
              },
            ),
          ]),
        ),
      );

      expect(
        repository.watchNotes('s1'),
        emits([
          Note(
            id: 'n1',
            subjectId: 's1',
            title: 'TCP',
            content: 'Handshake',
            updatedAt: updated.toLocal(),
          ),
        ]),
      );
    });

    test('maps a Firestore stream error to a Failure', () {
      when(() => ordered.snapshots())
          .thenAnswer((_) => Stream.error(firestoreError('unavailable')));

      expect(repository.watchNotes('s1'), emitsError(isA<NetworkFailure>()));
    });

    test('emits AuthFailure when signed out', () {
      signOut();

      expect(repository.watchNotes('s1'), emitsError(isA<AuthFailure>()));
    });
  });

  group('getNote', () {
    late MockDocumentSnapshot snapshot;

    setUp(() {
      snapshot = MockDocumentSnapshot();
      when(() => snapshot.id).thenReturn('n1');
      when(() => noteDoc.get()).thenAnswer((_) async => snapshot);
    });

    test('returns the note', () async {
      when(() => snapshot.exists).thenReturn(true);
      when(() => snapshot.data())
          .thenReturn({'title': 'TCP', 'content': 'Handshake'});

      final note = await repository.getNote(subjectId: 's1', noteId: 'n1');

      expect(
        note,
        const Note(
          id: 'n1',
          subjectId: 's1',
          title: 'TCP',
          content: 'Handshake',
        ),
      );
    });

    test('throws NotFoundFailure "This note was deleted" when it is gone', () {
      when(() => snapshot.exists).thenReturn(false);
      when(() => snapshot.data()).thenReturn(null);

      expect(
        repository.getNote(subjectId: 's1', noteId: 'n1'),
        throwsA(
          isA<NotFoundFailure>().having(
            (f) => f.message,
            'message',
            'This note was deleted',
          ),
        ),
      );
    });

    test('throws NetworkFailure when it cannot be read', () {
      when(() => noteDoc.get()).thenThrow(firestoreError('unavailable'));

      expect(
        repository.getNote(subjectId: 's1', noteId: 'n1'),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });

  group('createNote', () {
    late MockDocumentReference newDoc;

    setUp(() {
      newDoc = MockDocumentReference();
      when(() => notes.doc()).thenReturn(newDoc);
      when(() => newDoc.id).thenReturn('new');
    });

    test(
      'starts the write and returns without waiting for the server',
      () async {
        when(() => newDoc.set(any())).thenAnswer((_) => neverCompletes());

        await repository.createNote(
          subjectId: 's1',
          title: 'TCP',
          content: 'Handshake',
        );

        final written =
            verify(() => newDoc.set(captureAny())).captured.single as Json;
        expect(written, {
          'title': 'TCP',
          'content': 'Handshake',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      },
    );

    test('reports an error thrown while starting the write', () {
      when(() => newDoc.set(any())).thenThrow(firestoreError('unavailable'));

      expect(
        repository.createNote(subjectId: 's1', title: 'TCP', content: ''),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('throws AuthFailure when signed out', () {
      signOut();

      expect(
        repository.createNote(subjectId: 's1', title: 'TCP', content: ''),
        throwsA(isA<AuthFailure>()),
      );
    });
  });

  group('updateNote', () {
    test('starts an update that sets updatedAt (AC10)', () async {
      when(() => noteDoc.update(any())).thenAnswer((_) => neverCompletes());

      await repository.updateNote(
        subjectId: 's1',
        noteId: 'n1',
        title: 'UDP',
        content: 'Datagrams',
      );

      verify(
        () => noteDoc.update({
          'title': 'UDP',
          'content': 'Datagrams',
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      ).called(1);
    });

    test('a write rejected later does not surface as an error', () async {
      when(() => noteDoc.update(any()))
          .thenAnswer((_) => Future.error(firestoreError('not-found')));

      await expectLater(
        repository.updateNote(
          subjectId: 's1',
          noteId: 'n1',
          title: 'UDP',
          content: '',
        ),
        completes,
      );
    });
  });

  group('updateSummary', () {
    test(
      'starts an update of summary and summaryUpdatedAt only (F3 AC3)',
      () async {
        when(() => noteDoc.update(any())).thenAnswer((_) => neverCompletes());

        await repository.updateSummary(
          subjectId: 's1',
          noteId: 'n1',
          summary: 'A\nB\nC',
        );

        verify(
          () => noteDoc.update({
            'summary': 'A\nB\nC',
            'summaryUpdatedAt': FieldValue.serverTimestamp(),
          }),
        ).called(1);
      },
    );

    test('reports an error thrown while starting the write', () {
      when(() => noteDoc.update(any()))
          .thenThrow(firestoreError('permission-denied'));

      expect(
        repository.updateSummary(subjectId: 's1', noteId: 'n1', summary: 'A'),
        throwsA(isA<AuthFailure>()),
      );
    });

    test('throws AuthFailure when signed out', () {
      signOut();

      expect(
        repository.updateSummary(subjectId: 's1', noteId: 'n1', summary: 'A'),
        throwsA(isA<AuthFailure>()),
      );
    });
  });

  group('deleteNote', () {
    test('starts the delete and returns without waiting', () async {
      when(() => noteDoc.delete()).thenAnswer((_) => neverCompletes());

      await repository.deleteNote(subjectId: 's1', noteId: 'n1');

      verify(() => noteDoc.delete()).called(1);
    });

    test('throws AuthFailure when signed out', () {
      signOut();

      expect(
        repository.deleteNote(subjectId: 's1', noteId: 'n1'),
        throwsA(isA<AuthFailure>()),
      );
    });
  });
}
