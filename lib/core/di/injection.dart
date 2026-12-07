import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/register.dart';
import '../../features/auth/domain/usecases/send_password_reset.dart';
import '../../features/auth/domain/usecases/sign_in.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/update_display_name.dart';
import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/forgot_password_cubit.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/cubit/profile_cubit.dart';
import '../../features/auth/presentation/cubit/register_cubit.dart';

/// Service locator.
final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  // External Firebase SDK instances.
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  _registerAuth();
}

void _registerAuth() {
  sl
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(auth: sl(), firestore: sl()),
    )
    ..registerLazySingleton(() => WatchAuthState(sl()))
    ..registerLazySingleton(() => SignIn(sl()))
    ..registerLazySingleton(() => Register(sl()))
    ..registerLazySingleton(() => SignOut(sl()))
    ..registerLazySingleton(() => SendPasswordReset(sl()))
    ..registerLazySingleton(() => UpdateDisplayName(sl()))
    // The session Cubit lives as long as the app: the router listens to it.
    ..registerLazySingleton(
      () => AuthCubit(watchAuthState: sl(), signOut: sl()),
    )
    // Screen Cubits: a fresh one per page.
    ..registerFactory(() => LoginCubit(signIn: sl()))
    ..registerFactory(() => RegisterCubit(register: sl()))
    ..registerFactory(() => ForgotPasswordCubit(sendPasswordReset: sl()))
    ..registerFactory(() => ProfileCubit(updateDisplayName: sl()));
}
