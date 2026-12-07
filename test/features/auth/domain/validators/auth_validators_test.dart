import 'package:flutter_test/flutter_test.dart';

import 'package:studybuddy/features/auth/domain/validators/auth_validators.dart';

void main() {
  group('validateName', () {
    test('accepts a name of exactly 2 characters', () {
      expect(AuthValidators.validateName('Az'), isNull);
    });

    test('rejects a name of 1 character', () {
      expect(AuthValidators.validateName('A'), isNotNull);
    });

    test('rejects a name longer than 40 characters', () {
      expect(AuthValidators.validateName('a' * 41), isNotNull);
    });

    test('counts length after trimming spaces', () {
      expect(AuthValidators.validateName('   A   '), isNotNull);
    });
  });

  group('validateEmail', () {
    test('accepts a normal email', () {
      expect(AuthValidators.validateEmail('aziz@example.com'), isNull);
    });

    test('accepts an email with surrounding spaces and upper case', () {
      expect(AuthValidators.validateEmail('  Aziz@Example.COM '), isNull);
    });

    test('rejects an email without an @', () {
      expect(AuthValidators.validateEmail('aziz.example.com'), isNotNull);
    });

    test('rejects an email with no domain dot', () {
      expect(AuthValidators.validateEmail('aziz@example'), isNotNull);
    });
  });

  group('normalizeEmail', () {
    test('trims and lowercases', () {
      expect(
        AuthValidators.normalizeEmail(' Aziz@Example.com '),
        'aziz@example.com',
      );
    });
  });

  group('validatePassword', () {
    test('accepts a password of exactly 8 characters', () {
      expect(AuthValidators.validatePassword('12345678'), isNull);
    });

    test('rejects a password of 7 characters', () {
      expect(AuthValidators.validatePassword('1234567'), isNotNull);
    });
  });

  group('validatePasswordConfirmation', () {
    test('accepts matching passwords', () {
      expect(
        AuthValidators.validatePasswordConfirmation('secret123', 'secret123'),
        isNull,
      );
    });

    test('rejects different passwords', () {
      expect(
        AuthValidators.validatePasswordConfirmation('secret123', 'secret124'),
        isNotNull,
      );
    });
  });

  group('validateSignInPassword', () {
    test('rejects an empty password', () {
      expect(AuthValidators.validateSignInPassword(''), isNotNull);
    });

    test('accepts a short password that was set before the rule existed', () {
      expect(AuthValidators.validateSignInPassword('abc'), isNull);
    });
  });
}
