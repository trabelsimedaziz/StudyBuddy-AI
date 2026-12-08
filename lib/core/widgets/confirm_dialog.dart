import 'package:material_ui/material_ui.dart';

/// Asks [question]; resolves to true only when [confirmLabel] is tapped.
///
/// [message] adds a body line under the question. A [destructive] dialog
/// shows a warning icon and an error-colored confirm button.
Future<bool> confirmDialog(
  BuildContext context, {
  required String question,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  String? message,
  bool destructive = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final colors = Theme.of(context).colorScheme;
      return AlertDialog(
        icon: destructive
            ? Icon(Icons.warning_amber_rounded, color: colors.error)
            : null,
        title: Text(question, textAlign: TextAlign.center),
        content: message == null ? null : Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: colors.onError,
                  )
                : null,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}
