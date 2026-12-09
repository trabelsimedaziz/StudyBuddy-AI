import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/error_retry.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/validators/study_tools_rules.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/quiz_state.dart';
import 'ai_generate_prompt.dart';
import 'ai_loading_view.dart';
import 'quiz_question_card.dart';
import 'quiz_score_view.dart';

/// Quiz tab of the study hub (AC6–AC8).
class QuizTab extends StatelessWidget {
  const QuizTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) {
        final cubit = context.read<QuizCubit>();
        return switch (state.status) {
          QuizStatus.initial => AiGeneratePrompt(
            icon: Icons.quiz_outlined,
            title: 'Test yourself',
            description: '5 multiple-choice questions about this note.',
            buttonLabel: 'Generate quiz',
            enabled: StudyToolsRules.canUseAi(note),
            onGenerate: cubit.generate,
          ),
          QuizStatus.loading => const AiLoadingView(
            message: 'Writing your quiz…',
          ),
          QuizStatus.failure => ErrorRetry(
            message: state.errorMessage ?? "AI couldn't generate this.",
            onRetry: cubit.generate,
          ),
          QuizStatus.inProgress => QuizQuestionCard(
            state: state,
            onAnswer: cubit.answer,
            onNext: cubit.next,
          ),
          QuizStatus.finished => QuizScoreView(
            score: state.score,
            total: state.questions.length,
            onRetrySameQuiz: cubit.retrySameQuiz,
            onNewQuiz: cubit.newQuiz,
          ),
        };
      },
    );
  }
}
