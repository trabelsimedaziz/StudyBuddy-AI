import 'package:equatable/equatable.dart';

import 'auth_form_status.dart';

class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.status = AuthFormStatus.initial,
    this.errorMessage,
  });

  /// `success` means the "link sent" message is shown.
  final AuthFormStatus status;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, errorMessage];
}
