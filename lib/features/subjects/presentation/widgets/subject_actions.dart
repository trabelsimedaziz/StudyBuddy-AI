import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/confirm_dialog.dart';
import '../cubit/subjects_cubit.dart';
import 'subject_form_sheet.dart';

/// Rename flow shared by the subjects list and the notes page (AC4).
/// Resolves to the new name, or null when cancelled or failed.
Future<String?> renameSubjectFlow(
  BuildContext context, {
  required String subjectId,
  required String currentName,
}) async {
  final cubit = context.read<SubjectsCubit>();
  final result = await showSubjectFormSheet(
    context,
    title: 'Rename subject',
    submitLabel: 'Save',
    initialName: currentName,
    chooseColor: false,
  );
  if (result == null) return null;
  final renamed = await cubit.rename(subjectId: subjectId, name: result.name);
  return renamed ? result.name.trim() : null;
}

/// Delete flow shared by the subjects list and the notes page (AC5).
/// Resolves to true once the delete has started.
Future<bool> deleteSubjectFlow(
  BuildContext context, {
  required String subjectId,
  required String name,
}) async {
  final cubit = context.read<SubjectsCubit>();
  final count = await cubit.countNotes(subjectId);
  if (count == null || !context.mounted) return false;
  final confirmed = await confirmDialog(
    context,
    question: deleteSubjectQuestion(name, count),
    message: "This can't be undone.",
    confirmLabel: 'Delete',
    destructive: true,
  );
  if (!confirmed) return false;
  return cubit.delete(subjectId);
}

/// `Delete <name> and its N notes?` (AC5).
String deleteSubjectQuestion(String name, int noteCount) =>
    'Delete $name and its $noteCount ${noteCount == 1 ? 'note' : 'notes'}?';
