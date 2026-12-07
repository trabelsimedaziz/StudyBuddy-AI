import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/auth/data/models/app_user_model.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

class MockUser extends Mock implements User {}

void main() {
  group('AppUserModel.fromMap', () {
    test('reads email and displayName and takes the id from the doc id', () {
      final model = AppUserModel.fromMap('uid-1', {
        'email': 'ana@uni.edu',
        'displayName': 'Ana',
        'createdAt': Timestamp.fromMillisecondsSinceEpoch(0),
      });

      expect(model.id, 'uid-1');
      expect(model.email, 'ana@uni.edu');
      expect(model.displayName, 'Ana');
    });

    test('falls back to empty strings when fields are missing', () {
      final model = AppUserModel.fromMap('uid-1', <String, dynamic>{});

      expect(model.email, '');
      expect(model.displayName, '');
    });
  });

  group('AppUserModel.toMap', () {
    test('writes email, displayName and server timestamps, not the id', () {
      const model = AppUserModel(
        id: 'uid-1',
        email: 'ana@uni.edu',
        displayName: 'Ana',
      );

      final map = model.toMap();

      expect(map.keys, {'email', 'displayName', 'createdAt', 'updatedAt'});
      expect(map['email'], 'ana@uni.edu');
      expect(map['displayName'], 'Ana');
      expect(map['createdAt'], FieldValue.serverTimestamp());
      expect(map['updatedAt'], FieldValue.serverTimestamp());
    });

    test('round-trips through fromMap', () {
      const model = AppUserModel(
        id: 'uid-1',
        email: 'ana@uni.edu',
        displayName: 'Ana',
      );

      final copy = AppUserModel.fromMap('uid-1', model.toMap());

      expect(copy.toEntity(), model.toEntity());
    });
  });

  test('displayNameUpdate holds only displayName and updatedAt', () {
    final map = AppUserModel.displayNameUpdate('Bea');

    expect(map.keys, {'displayName', 'updatedAt'});
    expect(map['displayName'], 'Bea');
    expect(map['updatedAt'], FieldValue.serverTimestamp());
  });

  group('AppUserModel.fromFirebaseUser', () {
    test('maps uid, email and displayName', () {
      final user = MockUser();
      when(() => user.uid).thenReturn('uid-1');
      when(() => user.email).thenReturn('ana@uni.edu');
      when(() => user.displayName).thenReturn('Ana');

      final model = AppUserModel.fromFirebaseUser(user);

      expect(
        model.toEntity(),
        const AppUser(id: 'uid-1', email: 'ana@uni.edu', displayName: 'Ana'),
      );
    });

    test('uses empty strings when email or displayName is null', () {
      final user = MockUser();
      when(() => user.uid).thenReturn('uid-1');
      when(() => user.email).thenReturn(null);
      when(() => user.displayName).thenReturn(null);

      final model = AppUserModel.fromFirebaseUser(user);

      expect(model.email, '');
      expect(model.displayName, '');
    });
  });
}
