import 'package:equatable/equatable.dart';

import 'auth_form_status.dart';

class LoginState extends Equatable {
  const LoginState({this.status = AuthFormStatus.initial, this.errorMessage});

  final AuthFormStatus status;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, errorMessage];
}
