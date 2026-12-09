import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject_palette.dart';
import 'package:studybuddy/features/subjects/domain/validators/subject_validators.dart';

void main() {
  group('validateName', () {
    test('accepts 1 to 40 characters after trimming', () {
      expect(SubjectValidators.validateName('A'), isNull);
      expect(SubjectValidators.validateName('  Networks  '), isNull);
      expect(SubjectValidators.validateName('x' * 40), isNull);
    });

    test('rejects an empty or blank name', () {
      expect(SubjectValidators.validateName(''), 'Name is required');
      expect(SubjectValidators.validateName('   '), 'Name is required');
    });

    test('rejects more than 40 characters', () {
      expect(
        SubjectValidators.validateName('x' * 41),
        'Name must be at most 40 characters',
      );
    });
  });

  group('validateColor', () {
    test('accepts every palette color', () {
      for (final color in SubjectPalette.colors) {
        expect(SubjectValidators.validateColor(color), isNull);
      }
    });

    test('rejects a color outside the palette', () {
      expect(SubjectValidators.validateColor(0xFF123456), 'Pick a color');
    });
  });

  test('the palette has 8 distinct opaque colors (AC2)', () {
    expect(SubjectPalette.colors, hasLength(8));
    expect(SubjectPalette.colors.toSet(), hasLength(8));
    for (final color in SubjectPalette.colors) {
      expect(color >> 24, 0xFF);
    }
  });
}
