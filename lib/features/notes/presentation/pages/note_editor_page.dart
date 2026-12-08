import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/error_retry.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../../core/widgets/show_message.dart';
import '../../domain/entities/note.dart';
import '../../domain/validators/note_validators.dart';
import '../cubit/note_editor_cubit.dart';
import '../cubit/note_editor_state.dart';

/// `/subjects/:subjectId/notes/new` when [noteId] is null, otherwise
/// `/subjects/:subjectId/notes/:noteId` (AC9–AC13).
class NoteEditorPage extends StatelessWidget {
  const NoteEditorPage({super.key, required this.subjectId, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<NoteEditorCubit>()..open(subjectId: subjectId, noteId: noteId),
      child: _NoteEditorView(subjectId: subjectId),
    );
  }
}

class _NoteEditorView extends StatefulWidget {
  const _NoteEditorView({required this.subjectId});

  final String subjectId;

  @override
  State<_NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<_NoteEditorView> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _content = TextEditingController();

  /// The note whose text is in the fields; null for a new note.
  Note? _original;
  bool _filled = false;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  bool get _isDirty =>
      _title.text != (_original?.title ?? '') ||
      _content.text != (_original?.content ?? '');

  void _fill(Note? note) {
    if (_filled) return;
    _filled = true;
    _original = note;
    _title.text = note?.title ?? '';
    _content.text = note?.content ?? '';
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<NoteEditorCubit>().save(
      title: _title.text,
      content: _content.text,
    );
  }

  Future<void> _delete() async {
    final cubit = context.read<NoteEditorCubit>();
    final confirmed = await confirmDialog(
      context,
      question: 'Delete this note?',
      confirmLabel: 'Delete',
    );
    if (confirmed) await cubit.delete();
  }

  /// AC11: leaving with unsaved changes asks first.
  Future<void> _onPopBlocked() async {
    if (_isDirty) {
      final discard = await confirmDialog(
        context,
        question: 'Discard changes?',
        confirmLabel: 'Discard',
        cancelLabel: 'Keep editing',
      );
      if (!discard) return;
    }
    if (mounted) context.pop();
  }

  void _onStateChanged(BuildContext context, NoteEditorState state) {
    switch (state.status) {
      case NoteEditorStatus.ready:
        _fill(state.note);
      // AC10 and AC13: back to the list.
      case NoteEditorStatus.saved:
      case NoteEditorStatus.deleted:
        context.pop();
      // Spec § 7: "This note was deleted" and back to the list.
      case NoteEditorStatus.notFound:
        showMessage(context, state.errorMessage ?? 'This note was deleted');
        context.pop();
      case NoteEditorStatus.actionFailure:
        showMessage(context, state.errorMessage ?? 'Could not save');
      case NoteEditorStatus.loading:
      case NoteEditorStatus.loadFailure:
      case NoteEditorStatus.saving:
      case NoteEditorStatus.deleting:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoteEditorCubit, NoteEditorState>(
      listener: _onStateChanged,
      builder: (context, state) {
        final note = state.note;
        final busy =
            state.status == NoteEditorStatus.saving ||
            state.status == NoteEditorStatus.deleting;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _onPopBlocked();
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(note == null ? 'New note' : 'Edit note'),
              actions: [
                if (note != null) ...[
                  // AC12: open the study tools (F3).
                  IconButton(
                    tooltip: 'Study',
                    icon: const Icon(Icons.school_outlined),
                    onPressed: busy
                        ? null
                        : () => context.push(
                            AppRoutes.study(widget.subjectId, note.id),
                          ),
                  ),
                  IconButton(
                    tooltip: 'Delete note',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: busy ? null : _delete,
                  ),
                ],
              ],
            ),
            body: switch (state.status) {
              NoteEditorStatus.loading || NoteEditorStatus.notFound =>
                const Center(child: CircularProgressIndicator()),
              NoteEditorStatus.loadFailure => ErrorRetry(
                message: state.errorMessage ?? 'Could not open the note',
                onRetry: () => context.read<NoteEditorCubit>().retry(),
              ),
              _ => _NoteForm(
                formKey: _formKey,
                title: _title,
                content: _content,
                saving: busy,
                onSave: _save,
              ),
            },
          ),
        );
      },
    );
  }
}

class _NoteForm extends StatelessWidget {
  const _NoteForm({
    required this.formKey,
    required this.title,
    required this.content,
    required this.saving,
    required this.onSave,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController title;
  final TextEditingController content;
  final bool saving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: title,
            maxLength: NoteValidators.titleMaxLength,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Title',
              border: OutlineInputBorder(),
            ),
            validator: (value) => NoteValidators.validateTitle(value ?? ''),
          ),
          const SizedBox(height: 8),
          // AC9: the built-in counter shows "n/20000" as the user types.
          TextFormField(
            controller: content,
            maxLength: NoteValidators.contentMaxLength,
            minLines: 8,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Content',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
            validator: (value) => NoteValidators.validateContent(value ?? ''),
          ),
          const SizedBox(height: 16),
          LoadingButton(label: 'Save', loading: saving, onPressed: onSave),
        ],
      ),
    );
  }
}
