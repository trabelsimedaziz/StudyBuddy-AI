// Firestore marks several of these types @sealed; mocking them in tests is
// intended.
// ignore_for_file: subtype_of_sealed_class
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mocktail/mocktail.dart';

typedef Json = Map<String, dynamic>;

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class MockCollectionReference extends Mock
    implements CollectionReference<Json> {}

class MockDocumentReference extends Mock implements DocumentReference<Json> {}

class MockQuery extends Mock implements Query<Json> {}

class MockQuerySnapshot extends Mock implements QuerySnapshot<Json> {}

class MockQueryDocumentSnapshot extends Mock
    implements QueryDocumentSnapshot<Json> {}

class MockDocumentSnapshot extends Mock implements DocumentSnapshot<Json> {}

class MockWriteBatch extends Mock implements WriteBatch {}

class MockAggregateQuery extends Mock implements AggregateQuery {}

class MockAggregateQuerySnapshot extends Mock
    implements AggregateQuerySnapshot {}

FirebaseException firestoreError(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

/// A write that never reaches the server, like one queued while offline.
Future<void> neverCompletes() => Future<void>.delayed(const Duration(days: 1));

/// A query snapshot holding documents built from (id, data) pairs.
MockQuerySnapshot querySnapshotOf(
  List<(String, Json)> docs, {
  DocumentReference<Json> Function(String id)? referenceFor,
}) {
  final snapshot = MockQuerySnapshot();
  final mocks = [
    for (final (id, data) in docs)
      () {
        final doc = MockQueryDocumentSnapshot();
        when(() => doc.id).thenReturn(id);
        when(() => doc.data()).thenReturn(data);
        if (referenceFor != null) {
          when(() => doc.reference).thenReturn(referenceFor(id));
        }
        return doc;
      }(),
  ];
  when(() => snapshot.docs).thenReturn(mocks);
  return snapshot;
}

/// Wires `users/uid-1` for a signed-in user and returns the user document.
MockDocumentReference stubSignedInUserDoc({
  required MockFirebaseAuth auth,
  required MockFirebaseFirestore firestore,
}) {
  final user = MockUser();
  final users = MockCollectionReference();
  final userDoc = MockDocumentReference();
  when(() => user.uid).thenReturn('uid-1');
  when(() => auth.currentUser).thenReturn(user);
  when(() => firestore.collection('users')).thenReturn(users);
  when(() => users.doc('uid-1')).thenReturn(userDoc);
  return userDoc;
}
