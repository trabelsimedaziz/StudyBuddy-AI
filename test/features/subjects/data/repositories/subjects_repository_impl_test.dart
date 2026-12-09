import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/data/repositories/subjects_repository_impl.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';

import '../../../../helpers/firestore_mocks.dart';

void main() {
  late MockFirebaseAuth auth;
  late MockFirebaseFirestore firestore;
  late MockCollectionReference subjects;
  late MockDocumentReference subjectDoc;
  late MockCollectionReference notes;
  late SubjectsRepositoryImpl repository;

  final created = DateTime.utc(2026, 12, 1);

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
    registerFallbackValue(MockDocumentReference());
    registerFallbackValue(const GetOptions());
  });

  setUp(() {
    auth = MockFirebaseAuth();
    firestore = MockFirebaseFirestore();
    subjects = MockCollectionReference();
    subjectDoc = MockDocumentReference();
    notes = MockCollectionReference();
    repository = SubjectsRepositoryImpl(auth: auth, firestore: firestore);

    final userDoc = stubSignedInUserDoc(auth: auth, firestore: firestore);
    when(() => userDoc.collection('subjects')).thenReturn(subjects);
    when(() => subjects.doc('s1')).thenReturn(subjectDoc);
    when(() => subjectDoc.collection('notes')).thenReturn(notes);
  });

  void signOut() => when(() => auth.currentUser).thenReturn(null);

  group('watchSubjects', () {
    late MockQuery ordered;

    setUp(() {
      ordered = MockQuery();
      when(() => subjects.orderBy('createdAt')).thenReturn(ordered);
    });

    test('streams subjects ordered by createdAt ascending (AC3)', () {
      when(() => ordered.snapshots()).thenAnswer(
        (_) => Stream.value(
          querySnapshotOf([
            (
              's1',
              {
                'name': 'Networks',
                'colorValue': 1,
                'createdAt': Timestamp.fromDate(created),
              },
            ),
            ('s2', {'name': 'Algebra', 'colorValue': 2, 'createdAt': null}),
          ]),
        ),
      );

      expect(
        repository.watchSubjects(),
        emits([
          Subject(
            id: 's1',
            name: 'Networks',
            colorValue: 1,
            createdAt: created.toLocal(),
          ),
          const Subject(id: 's2', name: 'Algebra', colorValue: 2),
        ]),
      );
    });

    test('maps a Firestore stream error to a Failure', () {
      when(() => ordered.snapshots())
          .thenAnswer((_) => Stream.error(firestoreError('permission-denied')));

      expect(repository.watchSubjects(), emitsError(isA<AuthFailure>()));
    });

    test('emits AuthFailure when signed out', () {
      signOut();

      expect(repository.watchSubjects(), emitsError(isA<AuthFailure>()));
      verifyNever(() => firestore.collection(any()));
    });
  });

  group('createSubject', () {
    late MockDocumentReference newDoc;

    setUp(() {
      newDoc = MockDocumentReference();
      when(() => subjects.doc()).thenReturn(newDoc);
      when(() => newDoc.id).thenReturn('new');
    });

    test(
      'starts the write and returns without waiting for the server',
      () async {
        when(() => newDoc.set(any())).thenAnswer((_) => neverCompletes());

        await repository.createSubject(name: 'Networks', colorValue: 1);

        final written =
            verify(() => newDoc.set(captureAny())).captured.single as Json;
        expect(written, {
          'name': 'Networks',
          'colorValue': 1,
          'createdAt': FieldValue.serverTimestamp(),
        });
      },
    );

    test('reports an error thrown while starting the write', () {
      when(() => newDoc.set(any())).thenThrow(firestoreError('unavailable'));

      expect(
        repository.createSubject(name: 'Networks', colorValue: 1),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('a write rejected later does not surface as an error', () async {
      when(() => newDoc.set(any()))
          .thenAnswer((_) => Future.error(firestoreError('permission-denied')));

      await expectLater(
        repository.createSubject(name: 'Networks', colorValue: 1),
        completes,
      );
    });

    test('throws AuthFailure when signed out', () {
      signOut();

      expect(
        repository.createSubject(name: 'Networks', colorValue: 1),
        throwsA(isA<AuthFailure>()),
      );
    });
  });

  group('renameSubject', () {
    test('starts an update of the name only', () async {
      when(() => subjectDoc.update(any())).thenAnswer((_) => neverCompletes());

      await repository.renameSubject(subjectId: 's1', name: 'Algebra');

      verify(() => subjectDoc.update({'name': 'Algebra'})).called(1);
    });

    test('throws AuthFailure when signed out', () {
      signOut();

      expect(
        repository.renameSubject(subjectId: 's1', name: 'Algebra'),
        throwsA(isA<AuthFailure>()),
      );
    });
  });

  group('deleteSubject', () {
    late List<MockWriteBatch> batches;

    setUp(() {
      batches = [];
      when(() => firestore.batch()).thenAnswer((_) {
        final batch = MockWriteBatch();
        when(() => batch.commit()).thenAnswer((_) => neverCompletes());
        batches.add(batch);
        return batch;
      });
      when(() => subjectDoc.delete()).thenAnswer((_) => neverCompletes());
    });

    MockQuerySnapshot notesSnapshot(int count) => querySnapshotOf([
      for (var i = 0; i < count; i++) ('n$i', <String, dynamic>{}),
    ], referenceFor: (_) => MockDocumentReference());

    test('deletes notes in batches of 500, then the subject (AC5)', () async {
      when(() => notes.get()).thenAnswer((_) async => notesSnapshot(501));

      await repository.deleteSubject('s1');

      expect(batches, hasLength(2));
      verify(() => batches[0].delete(any())).called(500);
      verify(() => batches[1].delete(any())).called(1);
      verifyInOrder([
        () => batches[0].commit(),
        () => batches[1].commit(),
        () => subjectDoc.delete(),
      ]);
    });

    test('deletes just the subject when it has no notes', () async {
      when(() => notes.get()).thenAnswer((_) async => notesSnapshot(0));

      await repository.deleteSubject('s1');

      expect(batches, isEmpty);
      verify(() => subjectDoc.delete()).called(1);
    });

    test('throws and deletes nothing when the notes cannot be read', () async {
      when(() => notes.get()).thenThrow(firestoreError('unavailable'));

      await expectLater(
        repository.deleteSubject('s1'),
        throwsA(isA<NetworkFailure>()),
      );
      expect(batches, isEmpty);
      verifyNever(() => subjectDoc.delete());
    });
  });

  group('countNotes', () {
    late MockAggregateQuery countQuery;

    setUp(() {
      countQuery = MockAggregateQuery();
      when(() => notes.count()).thenReturn(countQuery);
    });

    test('returns the server count', () async {
      final snapshot = MockAggregateQuerySnapshot();
      when(() => snapshot.count).thenReturn(3);
      when(() => countQuery.get()).thenAnswer((_) async => snapshot);

      expect(await repository.countNotes('s1'), 3);
    });

    test('falls back to the cached notes when offline', () async {
      when(() => countQuery.get()).thenThrow(firestoreError('unavailable'));
      when(() => notes.get(any()))
          .thenAnswer((_) async => querySnapshotOf([('n1', {}), ('n2', {})]));

      expect(await repository.countNotes('s1'), 2);
      final options =
          verify(() => notes.get(captureAny())).captured.single as GetOptions;
      expect(options.source, Source.cache);
    });

    test('throws a Failure when neither source answers', () {
      when(() => countQuery.get()).thenThrow(firestoreError('unavailable'));
      when(() => notes.get(any())).thenThrow(firestoreError('unavailable'));

      expect(repository.countNotes('s1'), throwsA(isA<NetworkFailure>()));
    });
  });
}
