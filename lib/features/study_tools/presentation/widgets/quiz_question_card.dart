import 'package:material_ui/material_ui.dart';

import '../cubit/quiz_state.dart';

/// The current quiz question, its 4 options and, once answered, the
/// feedback and explanation (AC7).
class QuizQuestionCard extends StatelessWidget {
  const QuizQuestionCard({
    super.key,
    required this.state,
    required this.onAnswer,
    required this.onNext,
  });

  final QuizState state;
  final ValueChanged<int> onAnswer;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final question = state.current;
    if (question == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final total = state.questions.length;
    final position = state.currentIndex + 1;
    final answer = state.currentAnswer;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Text('$position / $total', style: theme.textTheme.labelLarge),
            const SizedBox(width: 12),
            Expanded(child: LinearProgressIndicator(value: position / total)),
          ],
        ),
        const SizedBox(height: 24),
        Text(question.question, style: theme.textTheme.titleLarge),
        const SizedBox(height: 16),
        for (var i = 0; i < question.options.length; i++)
          _OptionTile(
            label: question.options[i],
            outcome: _outcomeOf(i, answer, question.correctIndex),
            onTap: answer == null ? () => onAnswer(i) : null,
          ),
        if (answer != null) ...[
          const SizedBox(height: 16),
          _Feedback(
            correct: state.isCurrentCorrect,
            explanation: question.explanation,
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: onNext,
              child: Text(state.isLastQuestion ? 'See score' : 'Next'),
            ),
          ),
        ],
      ],
    );
  }

  static _Outcome _outcomeOf(int option, int? answer, int correct) {
    if (answer == null) return _Outcome.open;
    if (option == correct) return _Outcome.correct;
    if (option == answer) return _Outcome.wrong;
    return _Outcome.other;
  }
}

enum _Outcome { open, correct, wrong, other }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.outcome,
    required this.onTap,
  });

  final String label;
  final _Outcome outcome;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (
      Color? background,
      Color? foreground,
      IconData? icon,
    ) = switch (outcome) {
      _Outcome.correct => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
        Icons.check_circle,
      ),
      _Outcome.wrong => (
        colors.errorContainer,
        colors.onErrorContainer,
        Icons.cancel,
      ),
      _Outcome.open || _Outcome.other => (null, null, null),
    };
    return Card(
      color: background,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        onTap: onTap,
        title: Text(label, style: TextStyle(color: foreground)),
        trailing: icon == null ? null : Icon(icon, color: foreground),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.correct, required this.explanation});

  final bool correct;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      color: colors.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              correct ? 'Correct!' : 'Not quite.',
              style: theme.textTheme.titleMedium?.copyWith(
                color: correct ? colors.primary : colors.error,
              ),
            ),
            const SizedBox(height: 4),
            Text(explanation, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
