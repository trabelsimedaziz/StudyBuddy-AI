import 'package:material_ui/material_ui.dart';

import '../../domain/entities/subject.dart';

enum _SubjectMenuAction { rename, delete }

/// One subject: its color and name (AC3), with a Rename/Delete menu.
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
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: Color(subject.colorValue),
        child: Text(
          subject.name.isEmpty ? '?' : subject.name[0].toUpperCase(),
          style: const TextStyle(color: Colors.white),
        ),
      ),
      title: Text(subject.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: PopupMenuButton<_SubjectMenuAction>(
        tooltip: 'Subject actions',
        onSelected: (action) => switch (action) {
          _SubjectMenuAction.rename => onRename(),
          _SubjectMenuAction.delete => onDelete(),
        },
        itemBuilder: (_) => const [
          PopupMenuItem(
            value: _SubjectMenuAction.rename,
            child: Text('Rename'),
          ),
          PopupMenuItem(
            value: _SubjectMenuAction.delete,
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }
}
