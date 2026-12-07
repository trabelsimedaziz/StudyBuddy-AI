import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/register.dart';
import 'auth_form_status.dart';
import 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit({required this._register}) : super(const RegisterState());

  final Register _register;

  Future<void> submit({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    if (state.status == AuthFormStatus.loading) return;
    emit(const RegisterState(status: AuthFormStatus.loading));
    try {
      final user = await _register(
        displayName: displayName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      if (isClosed) return;
      emit(RegisterState(status: AuthFormStatus.success, user: user));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        RegisterState(
          status: AuthFormStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
