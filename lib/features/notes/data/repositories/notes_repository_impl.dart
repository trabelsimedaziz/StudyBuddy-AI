import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/fire_and_forget.dart';
import '../../../../core/error/firestore_error_mapper.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import '../models/note_model.dart';

/// Firestore implementation of [NotesRepository], scoped to the signed-in
/// user's `users/{uid}/subjects/{subjectId}/notes`.
class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl({required this._auth, required this._firestore});

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const String noteDeletedMessage = 'This note was deleted';

  /// Same path as SubjectsRepositoryImpl; kept local so the features stay
  /// apart.
  static const String _subjectsCollection = 'subjects';

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure(FirestoreErrorMessages.signedOut);
    }
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> _notes(
    String uid,
    String subjectId,
  ) => _firestore
      .collection('users')
      .doc(uid)
      .collection(_subjectsCollection)
      .doc(subjectId)
      .collection(NoteModel.collection);

  @override
  Stream<List<Note>> watchNotes(String subjectId) {
    final String uid;
    try {
      uid = _uid;
    } on Failure catch (failure) {
      return Stream.error(failure);
    }
    return _notes(uid, subjectId)
        .orderBy(NoteModel.updatedAtField, descending: true)
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              NoteModel.fromMap(
                doc.id,
                subjectId: subjectId,
                map: doc.data(),
              ).toEntity(),
          ],
        )
        .transform(
          StreamTransformer.fromHandlers(
            handleError: (error, stackTrace, sink) => sink.addError(
              error is FirebaseException
                  ? mapFirestoreErrorCode(error.code)
                  : error,
              stackTrace,
            ),
          ),
        );
  }

  @override
  Future<Note> getNote({
    required String subjectId,
    required String noteId,
  }) async {
    final ref = _notes(_uid, subjectId).doc(noteId);
    final DocumentSnapshot<Map<String, dynamic>> snapshot;
    try {
      // Offline this answers from the cache instead of hanging.
      snapshot = await ref.get();
    } on FirebaseException catch (e) {
      throw mapFirestoreErrorCode(e.code, notFoundMessage: noteDeletedMessage);
    }
    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      throw const NotFoundFailure(noteDeletedMessage);
    }
    return NoteModel.fromMap(
      snapshot.id,
      subjectId: subjectId,
      map: data,
    ).toEntity();
  }

  @override
  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  }) async {
    final ref = _notes(_uid, subjectId).doc();
    final model = NoteModel(
      id: ref.id,
      subjectId: subjectId,
      title: title,
      content: content,
    );
    _start(() => ref.set(model.toMap()));
  }

  @override
  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) async {
    final ref = _notes(_uid, subjectId).doc(noteId);
    _start(
      () => ref.update(NoteModel.updateMap(title: title, content: content)),
    );
  }

  @override
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  }) async {
    final ref = _notes(_uid, subjectId).doc(noteId);
    _start(() => ref.update(NoteModel.summaryMap(summary)));
  }

  @override
  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    final ref = _notes(_uid, subjectId).doc(noteId);
    _start(ref.delete);
  }

  /// Starts a write without awaiting the server, but still reports an error
  /// thrown while starting it.
  void _start(Future<void> Function() write) {
    try {
      fireAndForget(write());
    } on FirebaseException catch (e) {
      throw mapFirestoreErrorCode(e.code);
    }
  }
}
