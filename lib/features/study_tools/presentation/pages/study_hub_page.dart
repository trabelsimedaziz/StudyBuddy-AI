import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/error_retry.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/study_hub_cubit.dart';
import '../cubit/study_hub_state.dart';
import '../cubit/summary_cubit.dart';
import '../widgets/flashcards_tab.dart';
import '../widgets/quiz_tab.dart';
import '../widgets/summary_tab.dart';

/// `/subjects/:subjectId/notes/:noteId/study`: the note title and 3 tabs
/// (AC1).
class StudyHubPage extends StatelessWidget {
  const StudyHubPage({
    super.key,
    required this.subjectId,
    required this.noteId,
  });

  final String subjectId;
  final String noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<StudyHubCubit>()..open(subjectId: subjectId, noteId: noteId),
      child: BlocBuilder<StudyHubCubit, StudyHubState>(
        builder: (context, state) {
          final note = state.note;
          if (state.status == StudyHubStatus.loaded && note != null) {
            return _StudyTabs(note: note);
          }
          return Scaffold(
            appBar: AppBar(title: const Text('Study')),
            body: switch (state.status) {
              StudyHubStatus.failure => ErrorRetry(
                message: state.errorMessage ?? 'Could not open the note',
                onRetry: () => context.read<StudyHubCubit>().retry(),
              ),
              StudyHubStatus.notFound => Center(
                child: Text(state.errorMessage ?? 'This note was deleted'),
              ),
              StudyHubStatus.loading || StudyHubStatus.loaded => const Center(
                child: CircularProgressIndicator(),
              ),
            },
          );
        },
      ),
    );
  }
}

/// The tool Cubits live as long as the hub, so switching tabs keeps their
/// results, and leaving the page closes them (spec § 7).
class _StudyTabs extends StatelessWidget {
  const _StudyTabs({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<SummaryCubit>()..open(note)),
        BlocProvider(create: (_) => sl<QuizCubit>()..open(note)),
        BlocProvider(create: (_) => sl<FlashcardsCubit>()..open(note)),
      ],
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(note.title, overflow: TextOverflow.ellipsis),
            bottom: const TabBar(
              tabs: [
                Tab(icon: Icon(Icons.notes), text: 'Summary'),
                Tab(icon: Icon(Icons.quiz_outlined), text: 'Quiz'),
                Tab(icon: Icon(Icons.style_outlined), text: 'Flashcards'),
              ],
            ),
          ),
          body: TabBarView(
            // Swipes belong to the flashcards; tabs change by tapping.
            physics: const NeverScrollableScrollPhysics(),
            children: [
              SummaryTab(note: note),
              QuizTab(note: note),
              FlashcardsTab(note: note),
            ],
          ),
        ),
      ),
    );
  }
}
