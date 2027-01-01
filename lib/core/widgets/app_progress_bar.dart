import 'package:material_ui/material_ui.dart';

/// Rounded linear progress bar used by budgets, goals, loans and bill splits.
///
/// [value] is 0..1. The percentage is announced to screen readers together
/// with [semanticsLabel], so callers only describe *what* is progressing.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    required this.color,
    required this.semanticsLabel,
    this.semanticsValue,
    this.height = 8,
  });

  final double value;
  final Color color;
  final String semanticsLabel;
  final String? semanticsValue;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height >= 10 ? 8 : 6),
      child: LinearProgressIndicator(
        value: value,
        semanticsLabel: semanticsLabel,
        semanticsValue: semanticsValue,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        valueColor: AlwaysStoppedAnimation<Color>(color),
        minHeight: height,
      ),
    );
  }
}
