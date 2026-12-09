import 'package:material_ui/material_ui.dart';

import '../../domain/validators/study_tools_rules.dart';

/// Idle state of a study tab: nothing is generated until the user taps
/// Generate (AC1). Disabled with a hint for a short note (AC2).
class AiGeneratePrompt extends StatelessWidget {
  const AiGeneratePrompt({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.enabled,
    required this.onGenerate,
  });

  final IconData icon;
  final String title;
  final String description;
  final String buttonLabel;
  final bool enabled;
  final VoidCallback onGenerate;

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
              backgroundColor: colors.tertiaryContainer,
              child: Icon(icon, size: 40, color: colors.onTertiaryContainer),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: enabled ? onGenerate : null,
              icon: const Icon(Icons.auto_awesome),
              label: Text(buttonLabel),
            ),
            if (!enabled) ...[const SizedBox(height: 12), const TooShortHint()],
          ],
        ),
      ),
    );
  }
}

/// "Write at least 200 characters to use AI tools" (AC2).
class TooShortHint extends StatelessWidget {
  const TooShortHint({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      StudyToolsRules.tooShortHint,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
