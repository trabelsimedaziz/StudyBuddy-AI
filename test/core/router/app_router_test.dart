import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/core/router/app_routes.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/login_page.dart';
import 'package:studybuddy/features/auth/presentation/pages/profile_page.dart';
import 'package:studybuddy/features/auth/presentation/pages/splash_page.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/notes/presentation/pages/note_editor_page.dart';
import 'package:studybuddy/features/notes/presentation/pages/subject_notes_page.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_state.dart';
import 'package:studybuddy/features/study_tools/presentation/pages/study_hub_page.dart';
import 'package:studybuddy/features/subjects/presentation/pages/subjects_page.dart';

import '../../features/auth/presentation/auth_test_helpers.dart';
import '../../helpers/f2_mocks.dart';
import '../../helpers/f3_mocks.dart';

void main() {
  group('authRedirect', () {
    const cases = <(AuthStatus, String, String?)>[
      // Startup: wait on the splash screen (AC7).
      (AuthStatus.unknown, AppRoutes.subjects, AppRoutes.splash),
      (AuthStatus.unknown, AppRoutes.login, AppRoutes.splash),
      (AuthStatus.unknown, AppRoutes.splash, null),
      // Signed out: protected routes go to /login (AC8).
      (AuthStatus.unauthenticated, AppRoutes.subjects, AppRoutes.login),
      (AuthStatus.unauthenticated, AppRoutes.profile, AppRoutes.login),
      (AuthStatus.unauthenticated, AppRoutes.splash, AppRoutes.login),
      (AuthStatus.unauthenticated, AppRoutes.login, null),
      (AuthStatus.unauthenticated, AppRoutes.register, null),
      (AuthStatus.unauthenticated, AppRoutes.forgotPassword, null),
      // Signed in: leave the signed-out screens for /subjects (AC4).
      (AuthStatus.authenticated, AppRoutes.splash, AppRoutes.subjects),
      (AuthStatus.authenticated, AppRoutes.login, AppRoutes.subjects),
      (AuthStatus.authenticated, AppRoutes.forgotPassword, AppRoutes.subjects),
      (AuthStatus.authenticated, AppRoutes.subjects, null),
      (AuthStatus.authenticated, AppRoutes.profile, null),
      // Register navigates itself once the profile is written (AC1).
      (AuthStatus.authenticated, AppRoutes.register, null),
      // F2 routes are protected too.
      (AuthStatus.unauthenticated, '/subjects/s1', AppRoutes.login),
      (AuthStatus.unauthenticated, '/subjects/s1/notes/n1', AppRoutes.login),
      (AuthStatus.authenticated, '/subjects/s1', null),
      (AuthStatus.authenticated, '/subjects/s1/notes/new', null),
      (AuthStatus.authenticated, '/subjects/s1/notes/n1/study', null),
    ];

    for (final (status, location, expected) in cases) {
      test('${status.name} at $location -> ${expected ?? 'stay'}', () {
        expect(authRedirect(status: status, location: location), expected);
      });
    }
  });

  test('AppRoutes builds the F2 paths', () {
    expect(AppRoutes.subjectNotes('s1'), '/subjects/s1');
    expect(AppRoutes.newNote('s1'), '/subjects/s1/notes/new');
    expect(AppRoutes.note('s1', 'n1'), '/subjects/s1/notes/n1');
    expect(AppRoutes.study('s1', 'n1'), '/subjects/s1/notes/n1/study');
  });

  group('buildAppRouter', () {
    const ana = AppUser(id: 'uid-1', email: 'ana@uni.edu', displayName: 'Ana');
    const signedIn = AuthState(status: AuthStatus.authenticated, user: ana);
    const signedOut = AuthState(status: AuthStatus.unauthenticated);

    late MockAuthCubit authCubit;
    late StreamController<AuthState> states;
    late GoRouter router;
    late MockNotesCubit notesCubit;
    late MockNoteEditorCubit editorCubit;
    late MockStudyHubCubit studyHubCubit;

    setUp(() {
      authCubit = MockAuthCubit();
      states = StreamController<AuthState>.broadcast();

      final loginCubit = MockLoginCubit();
      when(() => loginCubit.state).thenReturn(const LoginState());
      final profileCubit = MockProfileCubit();
      when(() => profileCubit.state).thenReturn(const ProfileState());
      final subjectsCubit = MockSubjectsCubit();
      when(() => subjectsCubit.state)
          .thenReturn(const SubjectsState(status: SubjectsStatus.success));
      when(() => subjectsCubit.load()).thenAnswer((_) async {});
      notesCubit = MockNotesCubit();
      when(() => notesCubit.state)
          .thenReturn(const NotesState(status: NotesStatus.success));
      when(() => notesCubit.load(any(), subjectName: any(named: 'subjectName')))
          .thenAnswer((_) async {});
      studyHubCubit = MockStudyHubCubit();
      when(() => studyHubCubit.state).thenReturn(const StudyHubState());
      when(
        () => studyHubCubit.open(
          subjectId: any(named: 'subjectId'),
          noteId: any(named: 'noteId'),
        ),
      ).thenAnswer((_) async {});
      editorCubit = MockNoteEditorCubit();
      when(() => editorCubit.state).thenReturn(const NoteEditorState());
      when(
        () => editorCubit.open(
          subjectId: any(named: 'subjectId'),
          noteId: any(named: 'noteId'),
        ),
      ).thenAnswer((_) async {});
      sl
        ..registerFactory<LoginCubit>(() => loginCubit)
        ..registerFactory<ProfileCubit>(() => profileCubit)
        ..registerFactory<SubjectsCubit>(() => subjectsCubit)
        ..registerFactory<NotesCubit>(() => notesCubit)
        ..registerFactory<NoteEditorCubit>(() => editorCubit)
        ..registerFactory<StudyHubCubit>(() => studyHubCubit);
    });

    tearDown(() async {
      router.dispose();
      await states.close();
      await sl.reset();
    });

    Future<void> pumpApp(WidgetTester tester, AuthState initial) async {
      whenListen<AuthState>(authCubit, states.stream, initialState: initial);
      router = buildAppRouter(authCubit);
      await tester.pumpWidget(
        BlocProvider<AuthCubit>.value(
          value: authCubit,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();
    }

    Future<void> emit(WidgetTester tester, AuthState state) async {
      states.add(state);
      await tester.pump();
      await tester.pump();
    }

    testWidgets('waits on the splash, then opens /subjects for a returning '
        'user without showing /login (AC7)', (tester) async {
      await pumpApp(tester, const AuthState());
      expect(find.byType(SplashPage), findsOneWidget);

      await emit(tester, signedIn);

      expect(find.byType(SubjectsPage), findsOneWidget);
      expect(find.byType(LoginPage), findsNothing);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.subjects,
      );
    });

    testWidgets('sends a signed-out user from a protected route to /login '
        '(AC8)', (tester) async {
      await pumpApp(tester, const AuthState());

      await emit(tester, signedOut);

      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets('signing out from /profile lands on /login with nothing to '
        'go back to (AC12)', (tester) async {
      await pumpApp(tester, signedIn);
      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);

      await emit(tester, signedOut);
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
      expect(router.canPop(), isFalse);
    });

    testWidgets('/subjects/:subjectId opens the notes page with the name '
        'passed as extra', (tester) async {
      await pumpApp(tester, signedIn);

      unawaited(
        router.push(
          AppRoutes.subjectNotes('s1'),
          extra: const Subject(id: 's1', name: 'Networks', colorValue: 1),
        ),
      );
      await tester.pumpAndSettle();

      final page = tester.widget<SubjectNotesPage>(
        find.byType(SubjectNotesPage),
      );
      expect(page.subjectId, 's1');
      expect(page.subjectName, 'Networks');
      verify(() => notesCubit.load('s1', subjectName: 'Networks')).called(1);
    });

    testWidgets('notes/new opens an empty editor, not a note called "new"', (
      tester,
    ) async {
      await pumpApp(tester, signedIn);

      unawaited(router.push(AppRoutes.newNote('s1')));
      await tester.pumpAndSettle();

      final page = tester.widget<NoteEditorPage>(find.byType(NoteEditorPage));
      expect(page.subjectId, 's1');
      expect(page.noteId, isNull);
    });

    testWidgets('notes/:noteId opens that note, and study opens the study '
        'hub for it (F3)', (tester) async {
      await pumpApp(tester, signedIn);

      unawaited(router.push(AppRoutes.note('s1', 'n1')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<NoteEditorPage>(find.byType(NoteEditorPage)).noteId,
        'n1',
      );

      unawaited(router.push(AppRoutes.study('s1', 'n1')));
      // The hub shows a spinner while the note loads.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final hub = tester.widget<StudyHubPage>(find.byType(StudyHubPage));
      expect((hub.subjectId, hub.noteId), ('s1', 'n1'));
      verify(() => studyHubCubit.open(subjectId: 's1', noteId: 'n1')).called(1);
    });
  });
}
