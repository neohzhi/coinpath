import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Full-width main action of a form or sheet ("Add Account", "Save"). One place
/// that decides its size and ignores repeat taps while an async action runs, so
/// a double tap cannot save twice.
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.height = 52,
  });

  /// Null disables the button.
  final FutureOr<void> Function()? onPressed;
  final Widget child;
  final double height;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _running = false;

  Future<void> _press() async {
    if (_running) return;
    setState(() => _running = true);
    try {
      await widget.onPressed?.call();
    } finally {
      if (mounted) {
        setState(() => _running = false);
      } else {
        _running = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: double.infinity,
        minHeight: widget.height,
      ),
      child: ElevatedButton(
        onPressed: (widget.onPressed == null || _running) ? null : _press,
        child: widget.child,
      ),
    );
  }
}
