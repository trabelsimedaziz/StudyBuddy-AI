import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/presentation/widgets/edited_date.dart';

void main() {
  test('formats the local day, short month and year', () {
    expect(formatEditedDate(DateTime(2026, 12, 7, 15)), 'Edited 7 Dec 2026');
    expect(formatEditedDate(DateTime(2027, 1, 31)), 'Edited 31 Jan 2027');
  });

  test('a pending server timestamp reads as just now', () {
    expect(formatEditedDate(null), 'Edited just now');
  });
}
