import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/error_retry.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/validators/study_tools_rules.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/flashcards_state.dart';
import 'ai_generate_prompt.dart';
import 'ai_loading_view.dart';
import 'flip_card.dart';

/// Flashcards tab of the study hub (AC9, AC10).
class FlashcardsTab extends StatelessWidget {
  const FlashcardsTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      builder: (context, state) {
        final cubit = context.read<FlashcardsCubit>();
        return switch (state.status) {
          FlashcardsStatus.initial => AiGeneratePrompt(
            icon: Icons.style_outlined,
            title: 'Memorize with flashcards',
            description: '8 cards to flip through, made from this note.',
            buttonLabel: 'Generate flashcards',
            enabled: StudyToolsRules.canUseAi(note),
            onGenerate: cubit.generate,
          ),
          FlashcardsStatus.loading => const AiLoadingView(
            message: 'Making your flashcards…',
          ),
          FlashcardsStatus.failure => ErrorRetry(
            message: state.errorMessage ?? "AI couldn't generate this.",
            onRetry: cubit.generate,
          ),
          FlashcardsStatus.success => _Deck(
            state: state,
            onPageChanged: cubit.goTo,
          ),
        };
      },
    );
  }
}

/// Swipeable cards with a `3 / 8` counter and previous / next buttons.
/// Owns only the PageController (visual state).
class _Deck extends StatefulWidget {
  const _Deck({required this.state, required this.onPageChanged});

  final FlashcardsState state;
  final ValueChanged<int> onPageChanged;

  @override
  State<_Deck> createState() => _DeckState();
}

class _DeckState extends State<_Deck> {
  static const Duration _pageDuration = Duration(milliseconds: 250);

  late final PageController _controller = PageController(
    initialPage: widget.state.currentIndex,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cards = widget.state.cards;
    final index = widget.state.currentIndex;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text(
            '${index + 1} / ${cards.length}',
            style: theme.textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _controller,
            itemCount: cards.length,
            onPageChanged: widget.onPageChanged,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.all(16),
              child: FlipCard(
                key: ValueKey(i),
                front: cards[i].front,
                back: cards[i].back,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Previous card',
                icon: const Icon(Icons.chevron_left),
                onPressed: index > 0
                    ? () => _controller.previousPage(
                        duration: _pageDuration,
                        curve: Curves.easeOut,
                      )
                    : null,
              ),
              Expanded(
                child: Text(
                  'Tap a card to flip it',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Next card',
                icon: const Icon(Icons.chevron_right),
                onPressed: index < cards.length - 1
                    ? () => _controller.nextPage(
                        duration: _pageDuration,
                        curve: Curves.easeOut,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
