import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_retry.dart';
import '../../../../core/widgets/show_message.dart';
import '../../../subjects/presentation/cubit/subjects_cubit.dart';
import '../../../subjects/presentation/cubit/subjects_state.dart';
import '../../../subjects/presentation/widgets/subject_actions.dart';
import '../../domain/entities/note.dart';
import '../cubit/notes_cubit.dart';
import '../cubit/notes_state.dart';
import '../widgets/note_tile.dart';

enum _SubjectMenuAction { rename, delete }

/// `/subjects/:subjectId`. [subjectName] comes from the subjects list via
/// navigation; without it (e.g. after a hot restart) the title is "Notes".
class SubjectNotesPage extends StatelessWidget {
  const SubjectNotesPage({
    super.key,
    required this.subjectId,
    this.subjectName,
  });

  final String subjectId;
  final String? subjectName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              sl<NotesCubit>()..load(subjectId, subjectName: subjectName),
        ),
        // Only for the Rename/Delete menu: its list is never loaded here.
        BlocProvider(create: (_) => sl<SubjectsCubit>()),
      ],
      child: _SubjectNotesView(subjectId: subjectId),
    );
  }
}

class _SubjectNotesView extends StatelessWidget {
  const _SubjectNotesView({required this.subjectId});

  final String subjectId;

  void _newNote(BuildContext context) =>
      context.push(AppRoutes.newNote(subjectId));

  Future<void> _onMenu(BuildContext context, _SubjectMenuAction action) async {
    final notesCubit = context.read<NotesCubit>();
    final name = notesCubit.state.subjectName ?? '';
    switch (action) {
      case _SubjectMenuAction.rename:
        final newName = await renameSubjectFlow(
          context,
          subjectId: subjectId,
          currentName: name,
        );
        if (newName != null) notesCubit.subjectRenamed(newName);
      case _SubjectMenuAction.delete:
        final deleted = await deleteSubjectFlow(
          context,
          subjectId: subjectId,
          name: name.isEmpty ? 'this subject' : name,
        );
        if (deleted && context.mounted) context.go(AppRoutes.subjects);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SubjectsCubit, SubjectsState>(
      listenWhen: (previous, current) =>
          current.actionError != null &&
          current.actionError != previous.actionError,
      listener: (context, state) => showMessage(context, state.actionError!),
      child: Scaffold(
        appBar: AppBar(
          title: BlocSelector<NotesCubit, NotesState, String?>(
            selector: (state) => state.subjectName,
            builder: (context, name) => Text(name ?? 'Notes'),
          ),
          actions: [
            PopupMenuButton<_SubjectMenuAction>(
              tooltip: 'Subject actions',
              onSelected: (action) => _onMenu(context, action),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: _SubjectMenuAction.rename,
                  child: Text('Rename subject'),
                ),
                PopupMenuItem(
                  value: _SubjectMenuAction.delete,
                  child: Text('Delete subject'),
                ),
              ],
            ),
          ],
        ),
        body: BlocBuilder<NotesCubit, NotesState>(
          builder: (context, state) => switch (state.status) {
            NotesStatus.initial || NotesStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            NotesStatus.failure => ErrorRetry(
              message: state.errorMessage ?? 'Could not load the notes',
              onRetry: () => context.read<NotesCubit>().retry(),
            ),
            NotesStatus.success when state.notes.isEmpty => EmptyState(
              icon: Icons.note_alt_outlined,
              message: 'No notes yet',
              actionLabel: 'New note',
              onAction: () => _newNote(context),
            ),
            NotesStatus.success => _NotesList(
              subjectId: subjectId,
              notes: state.notes,
            ),
          },
        ),
        // AC8: the FAB opens the note editor.
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _newNote(context),
          icon: const Icon(Icons.add),
          label: const Text('New note'),
        ),
      ),
    );
  }
}

class _NotesList extends StatelessWidget {
  const _NotesList({required this.subjectId, required this.notes});

  final String subjectId;
  final List<Note> notes;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: notes.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final note = notes[index];
        return NoteTile(
          key: ValueKey(note.id),
          note: note,
          onTap: () => context.push(AppRoutes.note(subjectId, note.id)),
        );
      },
    );
  }
}
