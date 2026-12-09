import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/error_retry.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/validators/study_tools_rules.dart';
import '../cubit/summary_cubit.dart';
import '../cubit/summary_state.dart';
import 'ai_generate_prompt.dart';
import 'ai_loading_view.dart';
import 'summary_date.dart';

/// Summary tab of the study hub (AC3–AC5).
class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final canUseAi = StudyToolsRules.canUseAi(note);
    return BlocBuilder<SummaryCubit, SummaryState>(
      builder: (context, state) {
        final cubit = context.read<SummaryCubit>();
        return switch (state.status) {
          SummaryStatus.initial => AiGeneratePrompt(
            icon: Icons.notes,
            title: 'Summarize this note',
            description: 'Get 3 to 6 key points to re-read before class.',
            buttonLabel: 'Generate summary',
            enabled: canUseAi,
            onGenerate: cubit.generate,
          ),
          SummaryStatus.loading => const AiLoadingView(
            message: 'Summarizing your note…',
          ),
          SummaryStatus.failure => ErrorRetry(
            message: state.errorMessage ?? "AI couldn't generate this.",
            onRetry: cubit.generate,
          ),
          SummaryStatus.success => _SummaryView(
            state: state,
            canRegenerate: canUseAi,
            onRegenerate: cubit.generate,
          ),
        };
      },
    );
  }
}

class _SummaryView extends StatelessWidget {
  const _SummaryView({
    required this.state,
    required this.canRegenerate,
    required this.onRegenerate,
  });

  final SummaryState state;
  final bool canRegenerate;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (state.noteChanged) ...[
          Card(
            color: colors.tertiaryContainer,
            child: ListTile(
              leading: Icon(
                Icons.info_outline,
                color: colors.onTertiaryContainer,
              ),
              title: Text(
                'Your note changed since this summary',
                style: TextStyle(color: colors.onTertiaryContainer),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Text(
          formatSummaryDate(state.summaryUpdatedAt),
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final bullet in state.bullets)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '•',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(bullet, style: theme.textTheme.bodyLarge),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: OutlinedButton.icon(
            onPressed: canRegenerate ? onRegenerate : null,
            icon: const Icon(Icons.refresh),
            label: const Text('Regenerate'),
          ),
        ),
        if (!canRegenerate) ...[
          const SizedBox(height: 8),
          const TooShortHint(),
        ],
      ],
    );
  }
}
