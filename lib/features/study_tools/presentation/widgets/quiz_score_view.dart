import 'package:material_ui/material_ui.dart';

/// Final quiz score with Retry same quiz / New quiz (AC8).
class QuizScoreView extends StatelessWidget {
  const QuizScoreView({
    super.key,
    required this.score,
    required this.total,
    required this.onRetrySameQuiz,
    required this.onNewQuiz,
  });

  final int score;
  final int total;
  final VoidCallback onRetrySameQuiz;
  final VoidCallback onNewQuiz;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: colors.primaryContainer,
              child: Icon(
                Icons.emoji_events_outlined,
                size: 40,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text('Your score', style: theme.textTheme.titleMedium),
            Text('$score / $total', style: theme.textTheme.displaySmall),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: onRetrySameQuiz,
                  icon: const Icon(Icons.replay),
                  label: const Text('Retry same quiz'),
                ),
                FilledButton.icon(
                  onPressed: onNewQuiz,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('New quiz'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
