import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

// Firestore marks these types @sealed; mocking them in tests is intended.
// ignore: subtype_of_sealed_class
class MockCollectionReference extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class MockDocumentReference extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

class MockUser extends Mock implements User {}

class MockUserCredential extends Mock implements UserCredential {}

FirebaseException firestoreError(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

void main() {
  late MockFirebaseAuth auth;
  late MockFirebaseFirestore firestore;
  late MockCollectionReference users;
  late MockDocumentReference userDoc;
  late MockUser user;
  late MockUserCredential credential;
  late AuthRepositoryImpl repository;

  const ana = AppUser(id: 'uid-1', email: 'ana@uni.edu', displayName: 'Ana');

  setUpAll(() {
    registerFallbackValue(SetOptions(merge: true));
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    auth = MockFirebaseAuth();
    firestore = MockFirebaseFirestore();
    users = MockCollectionReference();
    userDoc = MockDocumentReference();
    user = MockUser();
    credential = MockUserCredential();
    repository = AuthRepositoryImpl(auth: auth, firestore: firestore);

    when(() => firestore.collection('users')).thenReturn(users);
    when(() => users.doc('uid-1')).thenReturn(userDoc);
    when(() => user.uid).thenReturn('uid-1');
    when(() => user.email).thenReturn('ana@uni.edu');
    when(() => user.displayName).thenReturn('Ana');
    when(() => credential.user).thenReturn(user);
    when(() => auth.signOut()).thenAnswer((_) async {});
  });

  group('authStateChanges', () {
    test('maps Firebase users to AppUser and null to null', () {
      when(() => auth.authStateChanges())
          .thenAnswer((_) => Stream.fromIterable([user, null]));

      expect(repository.authStateChanges(), emitsInOrder([ana, null]));
    });
  });

  group('currentUser', () {
    test('returns the signed-in user as AppUser', () {
      when(() => auth.currentUser).thenReturn(user);

      expect(repository.currentUser, ana);
    });

    test('returns null when signed out', () {
      when(() => auth.currentUser).thenReturn(null);

      expect(repository.currentUser, isNull);
    });
  });

  group('signIn', () {
    test('trims and lowercases the email and returns the user', () async {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => credential);

      final result = await repository.signIn(
        email: '  Ana@Uni.EDU ',
        password: 'secret123',
      );

      expect(result, ana);
      verify(
        () => auth.signInWithEmailAndPassword(
          email: 'ana@uni.edu',
          password: 'secret123',
        ),
      ).called(1);
    });

    test('throws AuthFailure "Wrong email or password" on bad credentials', () {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'invalid-credential'));

      expect(
        repository.signIn(email: 'ana@uni.edu', password: 'bad-pass'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            'Wrong email or password',
          ),
        ),
      );
    });

    test('throws NetworkFailure when offline', () {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'network-request-failed'));

      expect(
        repository.signIn(email: 'ana@uni.edu', password: 'secret123'),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });

  group('register', () {
    void stubCreateUser() {
      when(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => credential);
      when(() => user.updateDisplayName(any())).thenAnswer((_) async {});
    }

    test('creates the account with a normalized email, writes users/{uid} '
        'and returns the user', () async {
      stubCreateUser();
      when(() => userDoc.set(any())).thenAnswer((_) async {});

      final result = await repository.register(
        displayName: ' Ana ',
        email: ' ANA@uni.edu',
        password: 'secret123',
      );

      expect(result, ana);
      verify(
        () => auth.createUserWithEmailAndPassword(
          email: 'ana@uni.edu',
          password: 'secret123',
        ),
      ).called(1);
      verify(() => user.updateDisplayName('Ana')).called(1);
      final written =
          verify(() => userDoc.set(captureAny())).captured.single
              as Map<String, dynamic>;
      expect(written['displayName'], 'Ana');
      expect(written['email'], 'ana@uni.edu');
      expect(written['createdAt'], FieldValue.serverTimestamp());
      expect(written['updatedAt'], FieldValue.serverTimestamp());
      verifyNever(() => auth.signOut());
    });

    test('throws "This email is already used" and writes nothing', () async {
      when(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'email-already-in-use'));

      await expectLater(
        repository.register(
          displayName: 'Ana',
          email: 'ana@uni.edu',
          password: 'secret123',
        ),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            'This email is already used',
          ),
        ),
      );
      verifyNever(() => firestore.collection(any()));
    });

    test('retries the profile write once and succeeds', () async {
      stubCreateUser();
      var calls = 0;
      when(() => userDoc.set(any())).thenAnswer((_) async {
        calls++;
        if (calls == 1) throw firestoreError('unavailable');
      });

      final result = await repository.register(
        displayName: 'Ana',
        email: 'ana@uni.edu',
        password: 'secret123',
      );

      expect(result, ana);
      expect(calls, 2);
      verifyNever(() => auth.signOut());
    });

    test('signs out and throws when the profile write fails twice', () async {
      stubCreateUser();
      when(() => userDoc.set(any()))
          .thenThrow(firestoreError('permission-denied'));

      await expectLater(
        repository.register(
          displayName: 'Ana',
          email: 'ana@uni.edu',
          password: 'secret123',
        ),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            'Could not create your profile. Try again.',
          ),
        ),
      );
      verify(() => userDoc.set(any())).called(2);
      verify(() => auth.signOut()).called(1);
    });

    test(
      'signs out and writes no profile when the Auth name update fails',
      () async {
        stubCreateUser();
        when(() => user.updateDisplayName(any()))
            .thenThrow(FirebaseAuthException(code: 'network-request-failed'));

        await expectLater(
          repository.register(
            displayName: 'Ana',
            email: 'ana@uni.edu',
            password: 'secret123',
          ),
          throwsA(isA<NetworkFailure>()),
        );
        verifyNever(() => userDoc.set(any()));
        verify(() => auth.signOut()).called(1);
      },
    );
  });

  group('signOut', () {
    test('signs out of Firebase Auth', () async {
      await repository.signOut();

      verify(() => auth.signOut()).called(1);
    });

    test('throws a Failure when Firebase sign-out fails', () {
      when(() => auth.signOut())
          .thenThrow(FirebaseAuthException(code: 'network-request-failed'));

      expect(repository.signOut(), throwsA(isA<NetworkFailure>()));
    });
  });

  group('sendPasswordReset', () {
    test('sends the reset email to the normalized address', () async {
      when(() => auth.sendPasswordResetEmail(email: any(named: 'email')))
          .thenAnswer((_) async {});

      await repository.sendPasswordReset(' Ana@Uni.edu ');

      verify(() => auth.sendPasswordResetEmail(email: 'ana@uni.edu')).called(1);
    });

    test('completes normally when no account exists (AC9)', () async {
      when(() => auth.sendPasswordResetEmail(email: any(named: 'email')))
          .thenThrow(FirebaseAuthException(code: 'user-not-found'));

      await expectLater(
        repository.sendPasswordReset('ghost@uni.edu'),
        completes,
      );
    });

    test('throws AuthFailure on too-many-requests', () {
      when(() => auth.sendPasswordResetEmail(email: any(named: 'email')))
          .thenThrow(FirebaseAuthException(code: 'too-many-requests'));

      expect(
        repository.sendPasswordReset('ana@uni.edu'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            'Too many attempts. Wait a moment.',
          ),
        ),
      );
    });
  });

  group('updateDisplayName', () {
    test('merges the trimmed name and updatedAt into users/{uid} '
        'and updates the Auth profile', () async {
      when(() => auth.currentUser).thenReturn(user);
      when(() => userDoc.set(any(), any())).thenAnswer((_) async {});
      when(() => user.updateDisplayName(any())).thenAnswer((_) async {});

      await repository.updateDisplayName('  Bea ');

      final captured = verify(() => userDoc.set(captureAny(), captureAny()))
          .captured;
      final data = captured[0] as Map<String, dynamic>;
      final options = captured[1] as SetOptions;
      expect(data, {
        'displayName': 'Bea',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      expect(options.merge, isTrue);
      verify(() => user.updateDisplayName('Bea')).called(1);
    });

    test('throws AuthFailure when no user is signed in', () async {
      when(() => auth.currentUser).thenReturn(null);

      await expectLater(
        repository.updateDisplayName('Bea'),
        throwsA(isA<AuthFailure>()),
      );
      verifyNever(() => firestore.collection(any()));
    });

    test('throws NetworkFailure when Firestore is unavailable', () async {
      when(() => auth.currentUser).thenReturn(user);
      when(() => userDoc.set(any(), any()))
          .thenThrow(firestoreError('unavailable'));

      await expectLater(
        repository.updateDisplayName('Bea'),
        throwsA(isA<NetworkFailure>()),
      );
      verifyNever(() => user.updateDisplayName(any()));
    });

    test('throws AuthFailure "Could not save your profile" on other '
        'Firestore errors', () {
      when(() => auth.currentUser).thenReturn(user);
      when(() => userDoc.set(any(), any()))
          .thenThrow(firestoreError('permission-denied'));

      expect(
        repository.updateDisplayName('Bea'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            'Could not save your profile. Try again.',
          ),
        ),
      );
    });
  });
}
