import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/app_user_model.dart';
import 'auth_error_mapper.dart';

/// Firebase implementation of [AuthRepository]. The only auth class that
/// touches Firebase; every error leaves it as a [Failure].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this._auth, required this._firestore});

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection(AppUserModel.collection).doc(uid);

  static String _normalizeEmail(String email) => email.trim().toLowerCase();

  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(
    (user) =>
        user == null ? null : AppUserModel.fromFirebaseUser(user).toEntity(),
  );

  @override
  AppUser? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : AppUserModel.fromFirebaseUser(user).toEntity();
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: _normalizeEmail(email),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure(AuthErrorMessages.unknown);
      }
      return AppUserModel.fromFirebaseUser(user).toEntity();
    } on FirebaseAuthException catch (e) {
      throw mapAuthErrorCode(e.code);
    }
  }

  @override
  Future<AppUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final User user;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: _normalizeEmail(email),
        password: password,
      );
      final created = credential.user;
      if (created == null) {
        throw const AuthFailure(AuthErrorMessages.unknown);
      }
      user = created;
    } on FirebaseAuthException catch (e) {
      throw mapAuthErrorCode(e.code);
    }

    final model = AppUserModel(
      id: user.uid,
      email: user.email ?? _normalizeEmail(email),
      displayName: displayName.trim(),
    );

    // No half-created profile (spec § 7): on any failure, sign out and
    // surface the error. The Auth name goes first so that a failure there
    // leaves no Firestore document behind.
    try {
      await user.updateDisplayName(model.displayName);
      await _writeProfileWithOneRetry(model);
    } on FirebaseAuthException catch (e) {
      await _signOutQuietly();
      throw mapAuthErrorCode(e.code);
    } on FirebaseException catch (e) {
      await _signOutQuietly();
      throw mapProfileErrorCode(
        e.code,
        fallbackMessage: AuthErrorMessages.profileCreationFailed,
      );
    }

    return model.toEntity();
  }

  Future<void> _writeProfileWithOneRetry(AppUserModel model) async {
    final doc = _userDoc(model.id);
    try {
      await doc.set(model.toMap());
    } on FirebaseException {
      await doc.set(model.toMap());
    }
  }

  Future<void> _signOutQuietly() async {
    try {
      await _auth.signOut();
    } on FirebaseException {
      // The original error is the one the user needs to see.
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw mapAuthErrorCode(e.code);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: _normalizeEmail(email));
    } on FirebaseAuthException catch (e) {
      // Same outcome whether or not the account exists (AC9).
      if (e.code == 'user-not-found') return;
      throw mapAuthErrorCode(e.code);
    }
  }

  @override
  Future<void> updateDisplayName(String displayName) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure(AuthErrorMessages.signedOut);
    }
    final name = displayName.trim();
    try {
      await _userDoc(user.uid)
          .set(AppUserModel.displayNameUpdate(name), SetOptions(merge: true));
      await user.updateDisplayName(name);
    } on FirebaseAuthException catch (e) {
      throw mapAuthErrorCode(e.code);
    } on FirebaseException catch (e) {
      throw mapProfileErrorCode(
        e.code,
        fallbackMessage: AuthErrorMessages.profileUpdateFailed,
      );
    }
  }
}
