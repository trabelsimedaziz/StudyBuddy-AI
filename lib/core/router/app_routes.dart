/// Route paths (docs/product/features.md § Screen map).
abstract final class AppRoutes {
  /// Shown while the first auth-state event is pending at startup.
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String subjects = '/subjects';
  static const String profile = '/profile';

  /// Reachable while signed out.
  static const Set<String> public = {login, register, forgotPassword};

  // Child route patterns of /subjects, relative to their parent route.
  static const String subjectNotesPattern = ':subjectId';
  static const String newNotePattern = 'notes/new';
  static const String notePattern = 'notes/:noteId';
  static const String studyPattern = 'study';

  static const String subjectIdParam = 'subjectId';
  static const String noteIdParam = 'noteId';

  /// `/subjects/:subjectId`
  static String subjectNotes(String subjectId) => '$subjects/$subjectId';

  /// `/subjects/:subjectId/notes/new`
  static String newNote(String subjectId) =>
      '${subjectNotes(subjectId)}/notes/new';

  /// `/subjects/:subjectId/notes/:noteId`
  static String note(String subjectId, String noteId) =>
      '${subjectNotes(subjectId)}/notes/$noteId';

  /// `/subjects/:subjectId/notes/:noteId/study` (F3)
  static String study(String subjectId, String noteId) =>
      '${note(subjectId, noteId)}/study';
}
