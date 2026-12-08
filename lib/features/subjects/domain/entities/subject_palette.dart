/// The fixed palette of 8 subject colors (AC2), as ARGB ints so the
/// domain stays free of Flutter.
abstract final class SubjectPalette {
  static const List<int> colors = [
    0xFF3F51B5, // indigo
    0xFF009688, // teal
    0xFF4CAF50, // green
    0xFFFFC107, // amber
    0xFFFF9800, // orange
    0xFFF44336, // red
    0xFFE91E63, // pink
    0xFF9C27B0, // purple
  ];
}
