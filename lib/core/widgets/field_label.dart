import 'package:material_ui/material_ui.dart';

/// Bold caption above a form field ("Budget Name", "Spending Limit", ...).
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}
