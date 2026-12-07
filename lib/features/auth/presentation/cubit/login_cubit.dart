import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/sign_in.dart';
import 'auth_form_status.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit({required this._signIn}) : super(const LoginState());

  final SignIn _signIn;

  Future<void> submit({required String email, required String password}) async {
    if (state.status == AuthFormStatus.loading) return;
    emit(const LoginState(status: AuthFormStatus.loading));
    try {
      await _signIn(email: email, password: password);
      if (isClosed) return;
      emit(const LoginState(status: AuthFormStatus.success));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        LoginState(
          status: AuthFormStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
