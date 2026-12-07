import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

/// Service locator. Feature registrations are added per feature (Step 2+).
final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  // External Firebase SDK instances.
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  // Repositories, use cases and Cubits are registered by each feature.
}
