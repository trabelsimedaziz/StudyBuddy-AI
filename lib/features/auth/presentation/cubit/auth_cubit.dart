import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/watch_auth_state.dart';
import 'auth_state.dart';

/// Session Cubit: follows the auth-state stream and signs out.
/// Form submissions live in the per-screen Cubits.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required WatchAuthState watchAuthState, required this._signOut})
    : super(const AuthState()) {
    _subscription = watchAuthState().listen(_onUserChanged);
  }

  final SignOut _signOut;
  late final StreamSubscription<AppUser?> _subscription;

  void _onUserChanged(AppUser? user) {
    emit(
      user == null
          ? const AuthState(status: AuthStatus.unauthenticated)
          : AuthState(status: AuthStatus.authenticated, user: user),
    );
  }

  /// Keeps the session user in step after a profile change, because the
  /// auth-state stream does not re-emit when only the profile changes.
  void userUpdated(AppUser user) {
    if (state.status != AuthStatus.authenticated) return;
    emit(AuthState(status: AuthStatus.authenticated, user: user));
  }

  Future<void> signOut() async {
    try {
      await _signOut();
      // The auth-state stream emits null, which moves us to unauthenticated.
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(errorMessage: failure.message));
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
