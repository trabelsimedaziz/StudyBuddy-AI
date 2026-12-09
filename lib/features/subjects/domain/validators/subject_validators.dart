import '../entities/subject_palette.dart';

/// Pure-Dart subject rules (docs/specs/subjects-notes.md, AC2).
/// Each rule returns an error message, or null when the value is valid.
abstract final class SubjectValidators {
  static const int nameMaxLength = 40;

  static String? validateName(String name) {
    final length = name.trim().length;
    if (length == 0) return 'Name is required';
    if (length > nameMaxLength) {
      return 'Name must be at most $nameMaxLength characters';
    }
    return null;
  }

  static String? validateColor(int colorValue) =>
      SubjectPalette.colors.contains(colorValue) ? null : 'Pick a color';
}
