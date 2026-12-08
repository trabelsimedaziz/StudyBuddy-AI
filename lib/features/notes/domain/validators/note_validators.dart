/// Pure-Dart note rules (docs/specs/subjects-notes.md, AC9).
/// Each rule returns an error message, or null when the value is valid.
abstract final class NoteValidators {
  static const int titleMaxLength = 80;
  static const int contentMaxLength = 20000;

  static String? validateTitle(String title) {
    final length = title.trim().length;
    if (length == 0) return 'Title is required';
    if (length > titleMaxLength) {
      return 'Title must be at most $titleMaxLength characters';
    }
    return null;
  }

  static String? validateContent(String content) {
    if (content.length > contentMaxLength) {
      return 'Content must be at most 20 000 characters';
    }
    return null;
  }
}
