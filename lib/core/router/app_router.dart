import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/notes/presentation/pages/note_editor_page.dart';
import '../../features/notes/presentation/pages/subject_notes_page.dart';
import '../../features/subjects/domain/entities/subject.dart';
import '../../features/subjects/presentation/pages/subjects_page.dart';
import 'app_routes.dart';

/// Where to send the user for [status] at [location], or null to stay.
///
/// - unknown (startup) → splash, so a signed-in user never sees /login (AC7)
/// - signed out on a protected route → /login (AC8)
/// - signed in on splash, /login or /forgot-password → /subjects (AC4)
///
/// /register is left alone when signed in: the account exists before its
/// profile is written, and the page must stay to show a failed write. It
/// navigates to /subjects itself on success (AC1).
String? authRedirect({required AuthStatus status, required String location}) {
  switch (status) {
    case AuthStatus.unknown:
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    case AuthStatus.unauthenticated:
      return AppRoutes.public.contains(location) ? null : AppRoutes.login;
    case AuthStatus.authenticated:
      const leaveWhenSignedIn = {
        AppRoutes.splash,
        AppRoutes.login,
        AppRoutes.forgotPassword,
      };
      return leaveWhenSignedIn.contains(location) ? AppRoutes.subjects : null;
  }
}

GoRouter buildAppRouter(AuthCubit authCubit) => GoRouter(
  initialLocation: AppRoutes.subjects,
  refreshListenable: _StreamListenable(authCubit.stream),
  redirect: (context, state) => authRedirect(
    status: authCubit.state.status,
    location: state.matchedLocation,
  ),
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: AppRoutes.subjects,
      builder: (context, state) => const SubjectsPage(),
      routes: [
        GoRoute(
          path: AppRoutes.subjectNotesPattern,
          builder: (context, state) {
            final extra = state.extra;
            return SubjectNotesPage(
              subjectId: state.pathParameters[AppRoutes.subjectIdParam]!,
              // Passed by the subjects list; null after a hot restart.
              subjectName: extra is Subject ? extra.name : null,
              subjectColor: extra is Subject ? extra.colorValue : null,
            );
          },
          routes: [
            // Before notes/:noteId so that "new" is not read as an id.
            GoRoute(
              path: AppRoutes.newNotePattern,
              builder: (context, state) => NoteEditorPage(
                subjectId: state.pathParameters[AppRoutes.subjectIdParam]!,
              ),
            ),
            GoRoute(
              path: AppRoutes.notePattern,
              builder: (context, state) => NoteEditorPage(
                subjectId: state.pathParameters[AppRoutes.subjectIdParam]!,
                noteId: state.pathParameters[AppRoutes.noteIdParam],
              ),
              routes: [
                GoRoute(
                  path: AppRoutes.studyPattern,
                  builder: (context, state) => const _StudyPlaceholderPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.profile,
      builder: (context, state) => const ProfilePage(),
    ),
  ],
);

/// Re-runs the redirect on every auth state change.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// TODO(F3): replace with the study hub (docs/specs/ai-study-tools.md).
class _StudyPlaceholderPage extends StatelessWidget {
  const _StudyPlaceholderPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Study')),
      body: const Center(child: Text('Study tools arrive with F3')),
    );
  }
}
