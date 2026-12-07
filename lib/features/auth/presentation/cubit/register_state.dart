import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';
import 'auth_form_status.dart';

class RegisterState extends Equatable {
  const RegisterState({
    this.status = AuthFormStatus.initial,
    this.user,
    this.errorMessage,
  });

  final AuthFormStatus status;

  /// The created user, set on success.
  final AppUser? user;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, user, errorMessage];
}
