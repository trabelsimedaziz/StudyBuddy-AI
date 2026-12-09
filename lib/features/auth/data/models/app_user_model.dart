import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';

/// Firestore shape of `users/{uid}` (docs/architecture.md § 8).
///
/// The uid is the document id, so it is not stored as a field.
class AppUserModel {
  const AppUserModel({
    required this.id,
    required this.email,
    required this.displayName,
  });

  factory AppUserModel.fromMap(String id, Map<String, dynamic> map) {
    return AppUserModel(
      id: id,
      email: map[emailField] as String? ?? '',
      displayName: map[displayNameField] as String? ?? '',
    );
  }

  factory AppUserModel.fromFirebaseUser(User user) {
    return AppUserModel(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  static const String collection = 'users';
  static const String emailField = 'email';
  static const String displayNameField = 'displayName';
  static const String createdAtField = 'createdAt';
  static const String updatedAtField = 'updatedAt';

  final String id;
  final String email;
  final String displayName;

  /// Map written when the profile is created on register.
  Map<String, dynamic> toMap() => {
    emailField: email,
    displayNameField: displayName,
    createdAtField: FieldValue.serverTimestamp(),
    updatedAtField: FieldValue.serverTimestamp(),
  };

  /// Partial map merged into an existing profile when the name changes.
  static Map<String, dynamic> displayNameUpdate(String displayName) => {
    displayNameField: displayName,
    updatedAtField: FieldValue.serverTimestamp(),
  };

  AppUser toEntity() => AppUser(id: id, email: email, displayName: displayName);
}
