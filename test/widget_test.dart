import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('light theme uses Material 3 with a light colour scheme', () {
      final theme = AppTheme.light();

      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.brightness, Brightness.light);
    });

    test('dark theme uses Material 3 with a dark colour scheme', () {
      final theme = AppTheme.dark();

      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.brightness, Brightness.dark);
    });
  });

  group('Failure', () {
    test('keeps the user-facing message and is an Exception', () {
      const failure = NetworkFailure('No connection. Try again.');

      expect(failure, isA<Exception>());
      expect(failure.message, 'No connection. Try again.');
    });
  });
}
