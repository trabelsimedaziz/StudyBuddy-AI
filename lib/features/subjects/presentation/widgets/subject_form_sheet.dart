import 'package:material_ui/material_ui.dart';

import '../../domain/entities/subject_palette.dart';
import '../../domain/validators/subject_validators.dart';

/// What the sheet returns when submitted.
typedef SubjectFormResult = ({String name, int colorValue});

/// Bottom sheet to create a subject (name + color, AC2) or rename one
/// (name only, AC4). Resolves to null when dismissed.
Future<SubjectFormResult?> showSubjectFormSheet(
  BuildContext context, {
  required String title,
  required String submitLabel,
  String initialName = '',
  int? initialColor,
  bool chooseColor = true,
}) {
  return showModalBottomSheet<SubjectFormResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _SubjectFormSheet(
      title: title,
      submitLabel: submitLabel,
      initialName: initialName,
      initialColor: initialColor ?? SubjectPalette.colors.first,
      chooseColor: chooseColor,
    ),
  );
}

class _SubjectFormSheet extends StatefulWidget {
  const _SubjectFormSheet({
    required this.title,
    required this.submitLabel,
    required this.initialName,
    required this.initialColor,
    required this.chooseColor,
  });

  final String title;
  final String submitLabel;
  final String initialName;
  final int initialColor;
  final bool chooseColor;

  @override
  State<_SubjectFormSheet> createState() => _SubjectFormSheetState();
}

class _SubjectFormSheetState extends State<_SubjectFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initialName);
  late int _color = widget.initialColor;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context)
        .pop<SubjectFormResult>((name: _name.text, colorValue: _color));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: textTheme.headlineSmall),
            const SizedBox(height: 24),
            TextFormField(
              controller: _name,
              autofocus: true,
              maxLength: SubjectValidators.nameMaxLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) => SubjectValidators.validateName(value ?? ''),
              onFieldSubmitted: (_) => _submit(),
            ),
            if (widget.chooseColor) ...[
              const SizedBox(height: 8),
              Text('Color', style: textTheme.labelLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (index, color) in SubjectPalette.colors.indexed)
                    _ColorChoice(
                      color: color,
                      label: 'Color ${index + 1}',
                      selected: color == _color,
                      onTap: () => setState(() => _color = color),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _submit,
                  child: Text(widget.submitLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final int color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final swatch = Color(color);
    // Palette colors are fixed in both themes, so contrast with the swatch.
    final checkColor =
        ThemeData.estimateBrightnessForColor(swatch) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return Semantics(
      label: label,
      selected: selected,
      button: true,
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                width: 2,
                color: selected ? colors.onSurface : Colors.transparent,
              ),
            ),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: swatch,
              child: selected ? Icon(Icons.check, color: checkColor) : null,
            ),
          ),
        ),
      ),
    );
  }
}
