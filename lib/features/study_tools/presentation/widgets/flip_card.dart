import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A flashcard that flips between [front] and [back] on tap (AC10). The
/// flip is purely visual state, so it lives here.
class FlipCard extends StatefulWidget {
  const FlipCard({super.key, required this.front, required this.back});

  final String front;
  final String back;

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard> {
  bool _showBack = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _showBack = !_showBack),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _showBack ? math.pi : 0),
        duration: const Duration(milliseconds: 300),
        builder: (context, angle, _) {
          final backVisible = angle > math.pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: backVisible
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: _Face(
                      label: 'Answer',
                      text: widget.back,
                      back: true,
                    ),
                  )
                : _Face(label: 'Question', text: widget.front, back: false),
          );
        },
      ),
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({required this.label, required this.text, required this.back});

  final String label;
  final String text;
  final bool back;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = back ? colors.onPrimaryContainer : colors.onSurface;
    return Card(
      color: back ? colors.primaryContainer : colors.surfaceContainerHigh,
      child: SizedBox.expand(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
