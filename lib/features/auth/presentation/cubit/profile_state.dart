import 'package:equatable/equatable.dart';

import 'auth_form_status.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.status = AuthFormStatus.initial,
    this.savedDisplayName,
    this.errorMessage,
  });

  final AuthFormStatus status;

  /// The trimmed name that was saved, set on success.
  final String? savedDisplayName;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, savedDisplayName, errorMessage];
}
