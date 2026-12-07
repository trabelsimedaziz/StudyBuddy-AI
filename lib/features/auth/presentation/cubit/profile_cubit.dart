import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/update_display_name.dart';
import 'auth_form_status.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({required this._updateDisplayName})
    : super(const ProfileState());

  final UpdateDisplayName _updateDisplayName;

  Future<void> save(String displayName) async {
    if (state.status == AuthFormStatus.loading) return;
    emit(const ProfileState(status: AuthFormStatus.loading));
    try {
      await _updateDisplayName(displayName);
      if (isClosed) return;
      emit(
        ProfileState(
          status: AuthFormStatus.success,
          savedDisplayName: displayName.trim(),
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        ProfileState(
          status: AuthFormStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
