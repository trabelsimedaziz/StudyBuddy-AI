import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/domain/validators/note_validators.dart';

void main() {
  group('validateTitle (AC9)', () {
    test('accepts 1 to 80 characters after trimming', () {
      expect(NoteValidators.validateTitle('A'), isNull);
      expect(NoteValidators.validateTitle('  TCP handshake '), isNull);
      expect(NoteValidators.validateTitle('x' * 80), isNull);
    });

    test('rejects an empty or blank title', () {
      expect(NoteValidators.validateTitle(''), 'Title is required');
      expect(NoteValidators.validateTitle('  '), 'Title is required');
    });

    test('rejects more than 80 characters', () {
      expect(
        NoteValidators.validateTitle('x' * 81),
        'Title must be at most 80 characters',
      );
    });
  });

  group('validateContent (AC9)', () {
    test('accepts empty content and exactly 20 000 characters', () {
      expect(NoteValidators.validateContent(''), isNull);
      expect(NoteValidators.validateContent('x' * 20000), isNull);
    });

    test('rejects more than 20 000 characters', () {
      expect(
        NoteValidators.validateContent('x' * 20001),
        'Content must be at most 20 000 characters',
      );
    });
  });
}
