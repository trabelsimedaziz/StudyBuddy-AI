import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/send_password_reset.dart';
import 'auth_form_status.dart';
import 'forgot_password_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit({required this._sendPasswordReset})
    : super(const ForgotPasswordState());

  final SendPasswordReset _sendPasswordReset;

  Future<void> submit(String email) async {
    if (state.status == AuthFormStatus.loading) return;
    emit(const ForgotPasswordState(status: AuthFormStatus.loading));
    try {
      await _sendPasswordReset(email);
      if (isClosed) return;
      emit(const ForgotPasswordState(status: AuthFormStatus.success));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        ForgotPasswordState(
          status: AuthFormStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
