import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_retry.dart';
import '../../../../core/widgets/show_message.dart';
import '../../domain/entities/subject.dart';
import '../cubit/subjects_cubit.dart';
import '../cubit/subjects_state.dart';
import '../widgets/subject_actions.dart';
import '../widgets/subject_form_sheet.dart';
import '../widgets/subject_tile.dart';

/// `/subjects`, the home screen.
class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SubjectsCubit>()..load(),
      child: const _SubjectsView(),
    );
  }
}

class _SubjectsView extends StatelessWidget {
  const _SubjectsView();

  Future<void> _create(BuildContext context) async {
    final cubit = context.read<SubjectsCubit>();
    final result = await showSubjectFormSheet(
      context,
      title: 'New subject',
      submitLabel: 'Create',
    );
    if (result == null) return;
    await cubit.create(name: result.name, colorValue: result.colorValue);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person),
            onPressed: () => context.push(AppRoutes.profile),
          ),
        ],
      ),
      body: BlocConsumer<SubjectsCubit, SubjectsState>(
        listenWhen: (previous, current) =>
            current.actionError != null &&
            current.actionError != previous.actionError,
        listener: (context, state) => showMessage(context, state.actionError!),
        builder: (context, state) => switch (state.status) {
          SubjectsStatus.initial || SubjectsStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          SubjectsStatus.failure => ErrorRetry(
            message: state.errorMessage ?? 'Could not load your subjects',
            onRetry: () => context.read<SubjectsCubit>().load(),
          ),
          SubjectsStatus.success when state.subjects.isEmpty => EmptyState(
            icon: Icons.menu_book_outlined,
            message: 'No subjects yet',
            actionLabel: 'Create your first subject',
            onAction: () => _create(context),
          ),
          SubjectsStatus.success => _SubjectsList(subjects: state.subjects),
        },
      ),
      floatingActionButton: BlocBuilder<SubjectsCubit, SubjectsState>(
        buildWhen: (previous, current) =>
            (previous.status == SubjectsStatus.success &&
                previous.subjects.isNotEmpty) !=
            (current.status == SubjectsStatus.success &&
                current.subjects.isNotEmpty),
        builder: (context, state) =>
            state.status == SubjectsStatus.success && state.subjects.isNotEmpty
            ? FloatingActionButton.extended(
                onPressed: () => _create(context),
                icon: const Icon(Icons.add),
                label: const Text('New subject'),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}

class _SubjectsList extends StatelessWidget {
  const _SubjectsList({required this.subjects});

  final List<Subject> subjects;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: subjects.length,
      itemBuilder: (context, index) {
        final subject = subjects[index];
        return SubjectTile(
          key: ValueKey(subject.id),
          subject: subject,
          onTap: () =>
              context.push(AppRoutes.subjectNotes(subject.id), extra: subject),
          onRename: () => renameSubjectFlow(
            context,
            subjectId: subject.id,
            currentName: subject.name,
          ),
          onDelete: () => deleteSubjectFlow(
            context,
            subjectId: subject.id,
            name: subject.name,
          ),
        );
      },
    );
  }
}
