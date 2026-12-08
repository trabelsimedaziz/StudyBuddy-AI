import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/fire_and_forget.dart';
import '../../../../core/error/firestore_error_mapper.dart';
import '../../domain/entities/subject.dart';
import '../../domain/repositories/subjects_repository.dart';
import '../models/subject_model.dart';

/// Firestore implementation of [SubjectsRepository], scoped to the signed-in
/// user's `users/{uid}/subjects`.
class SubjectsRepositoryImpl implements SubjectsRepository {
  SubjectsRepositoryImpl({required this._auth, required this._firestore});

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Firestore's limit for one write batch.
  static const int batchLimit = 500;

  /// Same path as NotesRepositoryImpl; kept local so the features stay apart.
  static const String _notesCollection = 'notes';

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure(FirestoreErrorMessages.signedOut);
    }
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> _subjects(String uid) => _firestore
      .collection('users')
      .doc(uid)
      .collection(SubjectModel.collection);

  @override
  Stream<List<Subject>> watchSubjects() {
    final String uid;
    try {
      uid = _uid;
    } on Failure catch (failure) {
      return Stream.error(failure);
    }
    return _subjects(uid)
        .orderBy(SubjectModel.createdAtField)
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              SubjectModel.fromMap(doc.id, doc.data()).toEntity(),
          ],
        )
        .transform(_mapStreamErrors());
  }

  @override
  Future<void> createSubject({
    required String name,
    required int colorValue,
  }) async {
    final ref = _subjects(_uid).doc();
    final model = SubjectModel(id: ref.id, name: name, colorValue: colorValue);
    _start(() => ref.set(model.toMap()));
  }

  @override
  Future<void> renameSubject({
    required String subjectId,
    required String name,
  }) async {
    final ref = _subjects(_uid).doc(subjectId);
    _start(() => ref.update(SubjectModel.renameMap(name)));
  }

  @override
  Future<void> deleteSubject(String subjectId) async {
    final subject = _subjects(_uid).doc(subjectId);
    final QuerySnapshot<Map<String, dynamic>> notes;
    try {
      // Offline this answers from the cache instead of hanging.
      notes = await subject.collection(_notesCollection).get();
    } on FirebaseException catch (e) {
      throw mapFirestoreErrorCode(e.code);
    }

    // The client SDK does not cascade: notes first, in batches (spec § 7).
    final docs = notes.docs;
    for (var start = 0; start < docs.length; start += batchLimit) {
      final batch = _firestore.batch();
      final end = start + batchLimit < docs.length
          ? start + batchLimit
          : docs.length;
      for (final doc in docs.sublist(start, end)) {
        batch.delete(doc.reference);
      }
      _start(batch.commit);
    }
    _start(subject.delete);
  }

  @override
  Future<int> countNotes(String subjectId) async {
    final notes = _subjects(_uid).doc(subjectId).collection(_notesCollection);
    try {
      final snapshot = await notes.count().get();
      return snapshot.count ?? 0;
    } on FirebaseException {
      // count() needs the server; offline, count what the cache holds.
      try {
        final cached = await notes.get(const GetOptions(source: Source.cache));
        return cached.docs.length;
      } on FirebaseException catch (e) {
        throw mapFirestoreErrorCode(e.code);
      }
    }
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

  static StreamTransformer<List<Subject>, List<Subject>> _mapStreamErrors() =>
      StreamTransformer.fromHandlers(
        handleError: (error, stackTrace, sink) => sink.addError(
          error is FirebaseException
              ? mapFirestoreErrorCode(error.code)
              : error,
          stackTrace,
        ),
      );
}
