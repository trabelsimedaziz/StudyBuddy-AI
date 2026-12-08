import 'package:material_ui/material_ui.dart';

import '../../domain/entities/subject.dart';

enum _SubjectMenuAction { rename, delete }

/// One subject card: its color and name (AC3), with a Rename/Delete menu.
class SubjectTile extends StatelessWidget {
  const SubjectTile({
    super.key,
    required this.subject,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
  });

  final Subject subject;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.only(left: 16, right: 4),
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: Color(subject.colorValue),
        ),
        title: Text(
          subject.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium,
        ),
        trailing: PopupMenuButton<_SubjectMenuAction>(
          tooltip: 'Subject actions',
          onSelected: (action) => switch (action) {
            _SubjectMenuAction.rename => onRename(),
            _SubjectMenuAction.delete => onDelete(),
          },
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: _SubjectMenuAction.rename,
              child: Text('Rename'),
            ),
            PopupMenuItem(
              value: _SubjectMenuAction.delete,
              child: Text('Delete', style: TextStyle(color: colors.error)),
            ),
          ],
        ),
      ),
    );
  }
}
