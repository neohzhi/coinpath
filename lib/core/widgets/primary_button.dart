import 'package:material_ui/material_ui.dart';

/// Full-width main action of a form or sheet ("Add Account", "Save"). One place
/// that decides its size, so every screen's main button matches.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.height = 52,
  });

  /// Null disables the button.
  final VoidCallback? onPressed;
  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(onPressed: onPressed, child: child),
    );
  }
}
