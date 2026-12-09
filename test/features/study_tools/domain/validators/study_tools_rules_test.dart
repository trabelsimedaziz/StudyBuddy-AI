import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/validators/study_tools_rules.dart';

void main() {
  Note noteWith({
    String content = '',
    DateTime? updatedAt,
    String? summary,
    DateTime? summaryUpdatedAt,
  }) => Note(
    id: 'n1',
    subjectId: 's1',
    title: 'TCP',
    content: content,
    updatedAt: updatedAt,
    summary: summary,
    summaryUpdatedAt: summaryUpdatedAt,
  );

  group('canUseAi (AC2)', () {
    test('is false for 199 characters', () {
      expect(StudyToolsRules.canUseAi(noteWith(content: 'a' * 199)), isFalse);
    });

    test('is true for exactly 200 characters', () {
      expect(StudyToolsRules.canUseAi(noteWith(content: 'a' * 200)), isTrue);
    });

    test('counts whitespace, like the editor counter', () {
      expect(
        StudyToolsRules.canUseAi(noteWith(content: '${'a' * 190}${' ' * 10}')),
        isTrue,
      );
    });

    test('the hint names the minimum', () {
      expect(
        StudyToolsRules.tooShortHint,
        'Write at least 200 characters to use AI tools',
      );
    });
  });

  group('isSummaryOutdated (AC5)', () {
    final summarized = DateTime.utc(2026, 12, 2);

    test('is true when the note was edited after the summary', () {
      expect(
        StudyToolsRules.isSummaryOutdated(
          noteWith(
            summary: 'A',
            summaryUpdatedAt: summarized,
            updatedAt: summarized.add(const Duration(minutes: 1)),
          ),
        ),
        isTrue,
      );
    });

    test('is false when the summary is newer than the note', () {
      expect(
        StudyToolsRules.isSummaryOutdated(
          noteWith(
            summary: 'A',
            summaryUpdatedAt: summarized,
            updatedAt: summarized.subtract(const Duration(minutes: 1)),
          ),
        ),
        isFalse,
      );
    });

    test('is false without a summary date', () {
      expect(
        StudyToolsRules.isSummaryOutdated(
          noteWith(summary: 'A', updatedAt: summarized),
        ),
        isFalse,
      );
    });

    test('is false without a summary', () {
      expect(
        StudyToolsRules.isSummaryOutdated(
          noteWith(summaryUpdatedAt: summarized, updatedAt: DateTime.now()),
        ),
        isFalse,
      );
    });

    test('is true while an edit timestamp is still pending', () {
      expect(
        StudyToolsRules.isSummaryOutdated(
          noteWith(summary: 'A', summaryUpdatedAt: summarized),
        ),
        isTrue,
      );
    });
  });
}
