import 'package:material_ui/material_ui.dart';

import '../../domain/entities/note.dart';
import 'edited_date.dart';

/// Note card: title, the first 2 lines of content and the last-edited date
/// (AC6), plus a "Summary" chip once F3 has summarized it.
class NoteTile extends StatelessWidget {
  const NoteTile({super.key, required this.note, required this.onTap});

  final Note note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasSummary = note.summary?.trim().isNotEmpty ?? false;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                note.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              if (note.content.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  note.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      formatEditedDate(note.updatedAt),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.outline,
                      ),
                    ),
                  ),
                  if (hasSummary)
                    Chip(
                      avatar: Icon(
                        Icons.auto_awesome,
                        size: 16,
                        color: colors.onTertiaryContainer,
                      ),
                      label: const Text('Summary'),
                      labelStyle: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onTertiaryContainer,
                      ),
                      backgroundColor: colors.tertiaryContainer,
                      side: BorderSide.none,
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
