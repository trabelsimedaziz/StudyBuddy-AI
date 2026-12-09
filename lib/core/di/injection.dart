import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart';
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
import '../../features/notes/data/repositories/notes_repository_impl.dart';
import '../../features/notes/domain/repositories/notes_repository.dart';
import '../../features/notes/domain/usecases/create_note.dart';
import '../../features/notes/domain/usecases/delete_note.dart';
import '../../features/notes/domain/usecases/get_note.dart';
import '../../features/notes/domain/usecases/update_note.dart';
import '../../features/notes/domain/usecases/watch_notes.dart';
import '../../features/notes/presentation/cubit/note_editor_cubit.dart';
import '../../features/notes/presentation/cubit/notes_cubit.dart';
import '../../features/study_tools/data/repositories/study_ai_repository_impl.dart';
import '../../features/study_tools/domain/repositories/study_ai_repository.dart';
import '../../features/study_tools/domain/usecases/generate_flashcards.dart';
import '../../features/study_tools/domain/usecases/generate_quiz.dart';
import '../../features/study_tools/domain/usecases/summarize_note.dart';
import '../../features/study_tools/presentation/cubit/flashcards_cubit.dart';
import '../../features/study_tools/presentation/cubit/quiz_cubit.dart';
import '../../features/study_tools/presentation/cubit/study_hub_cubit.dart';
import '../../features/study_tools/presentation/cubit/summary_cubit.dart';
import '../../features/subjects/data/repositories/subjects_repository_impl.dart';
import '../../features/subjects/domain/repositories/subjects_repository.dart';
import '../../features/subjects/domain/usecases/count_subject_notes.dart';
import '../../features/subjects/domain/usecases/create_subject.dart';
import '../../features/subjects/domain/usecases/delete_subject.dart';
import '../../features/subjects/domain/usecases/rename_subject.dart';
import '../../features/subjects/domain/usecases/watch_subjects.dart';
import '../../features/subjects/presentation/cubit/subjects_cubit.dart';
import '../ai/ai_config.dart';

/// Service locator.
final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  // External Firebase SDK instances.
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  _registerAuth();
  _registerSubjects();
  _registerNotes();
  _registerStudyTools();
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

void _registerSubjects() {
  sl
    ..registerLazySingleton<SubjectsRepository>(
      () => SubjectsRepositoryImpl(auth: sl(), firestore: sl()),
    )
    ..registerLazySingleton(() => WatchSubjects(sl()))
    ..registerLazySingleton(() => CreateSubject(sl()))
    ..registerLazySingleton(() => RenameSubject(sl()))
    ..registerLazySingleton(() => DeleteSubject(sl()))
    ..registerLazySingleton(() => CountSubjectNotes(sl()))
    ..registerFactory(
      () => SubjectsCubit(
        watchSubjects: sl(),
        createSubject: sl(),
        renameSubject: sl(),
        deleteSubject: sl(),
        countSubjectNotes: sl(),
      ),
    );
}

void _registerNotes() {
  sl
    ..registerLazySingleton<NotesRepository>(
      () => NotesRepositoryImpl(auth: sl(), firestore: sl()),
    )
    ..registerLazySingleton(() => WatchNotes(sl()))
    ..registerLazySingleton(() => GetNote(sl()))
    ..registerLazySingleton(() => CreateNote(sl()))
    ..registerLazySingleton(() => UpdateNote(sl()))
    ..registerLazySingleton(() => DeleteNote(sl()))
    ..registerFactory(() => NotesCubit(watchNotes: sl()))
    ..registerFactory(
      () => NoteEditorCubit(
        getNote: sl(),
        createNote: sl(),
        updateNote: sl(),
        deleteNote: sl(),
      ),
    );
}

void _registerStudyTools() {
  sl
    // Gemini Developer API; App Check (activated in main.dart) is picked up
    // by the SDK. Created on first use, so no AI call happens at startup.
    ..registerLazySingleton<StudyAiRepository>(
      () => StudyAiRepositoryImpl.fromModel(
        FirebaseAI.googleAI().generativeModel(model: geminiModelName),
      ),
    )
    ..registerLazySingleton(() => SummarizeNote(sl(), sl()))
    ..registerLazySingleton(() => GenerateQuiz(sl()))
    ..registerLazySingleton(() => GenerateFlashcards(sl()))
    ..registerFactory(() => StudyHubCubit(getNote: sl()))
    ..registerFactory(() => SummaryCubit(summarizeNote: sl()))
    ..registerFactory(() => QuizCubit(generateQuiz: sl()))
    ..registerFactory(() => FlashcardsCubit(generateFlashcards: sl()));
}
