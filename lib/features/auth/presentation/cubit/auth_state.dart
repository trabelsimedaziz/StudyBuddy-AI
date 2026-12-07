import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';

/// `unknown` until the first auth-state event arrives at startup.
enum AuthStatus { unknown, authenticated, unauthenticated }

/// App-wide session state. Drives the router redirect.
class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.errorMessage,
  });

  final AuthStatus status;
  final AppUser? user;

  /// Set when sign-out fails; cleared by the next state.
  final String? errorMessage;

  AuthState copyWith({
    AuthStatus? status,
    AppUser? user,
    String? errorMessage,
  }) => AuthState(
    status: status ?? this.status,
    user: user ?? this.user,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [status, user, errorMessage];
}
