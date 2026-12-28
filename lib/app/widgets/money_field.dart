import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/utils/money_entry.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Controller for a [MoneyField]. The text is always a formatted amount
/// ("1,234.56"); read the value with [amount], never by parsing [text].
class MoneyEditingController extends TextEditingController {
  /// [amount] is the starting value. A required field with no value starts at
  /// "0.00"; an [optional] field starts empty.
  MoneyEditingController({
    double? amount,
    this.decimals = 2,
    this.allowNegative = false,
    this.optional = false,
  }) : super(
         text: MoneyEntry.textFor(
           amount,
           decimals: decimals,
           optional: optional,
         ),
       );

  /// Digits after the decimal point (0 for currencies without cents).
  final int decimals;
  final bool allowNegative;

  /// An empty box means "no value" (e.g. the filter's minimum) instead of 0.00.
  final bool optional;

  /// The value shown. `null` only for an empty [optional] field.
  double? get amount => MoneyEntry.toAmount(text, decimals: decimals);

  bool get isZero => (amount ?? 0) == 0;
  bool get isNegative => MoneyEntry.isNegative(text);

  void _write(String t) {
    value = TextEditingValue(
      text: t,
      selection: TextSelection.collapsed(offset: t.length),
    );
  }

  @protected
  void applyAmount(double? value) {
    if (value != null && !value.isFinite) return;
    final clamped = (value != null && !allowNegative && value < 0)
        ? 0.0
        : value;
    _write(MoneyEntry.textFor(clamped, decimals: decimals, optional: optional));
  }

  void setAmount(double? value) => applyAmount(value);

  void addAmount(double delta) {
    final next = (amount ?? 0) + delta;
    if (!next.isFinite) return;
    if (!allowNegative && next < 0) return;
    final scaled = next.abs() * MoneyEntry.scale(decimals);
    if (!scaled.isFinite || scaled.round() > MoneyEntry.maxMinor) return;
    applyAmount(next);
  }

  /// Positive <-> negative (for keyboards without a minus key).
  void toggleSign() {
    if (!allowNegative) return;
    final raw = isNegative
        ? text.replaceAll(RegExp('[-\u2212\uFF0D]'), '')
        : '-$text';
    _write(
      MoneyEntry.reformat(
            raw,
            decimals: decimals,
            allowNegative: true,
            optional: optional,
          ) ??
          text,
    );
  }
}

/// Applies [MoneyEntry] to every keystroke and keeps the cursor at the end.
class MoneyInputFormatter extends TextInputFormatter {
  const MoneyInputFormatter({
    required this.decimals,
    this.allowNegative = false,
    this.optional = false,
  });

  final int decimals;
  final bool allowNegative;
  final bool optional;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = MoneyEntry.reformat(
      newValue.text,
      decimals: decimals,
      allowNegative: allowNegative,
      optional: optional,
    );
    if (text == null) {
      // Allow Backspace to shrink an imported value that started over 12 digits.
      if (MoneyEntry.digitCount(newValue.text) <
          MoneyEntry.digitCount(oldValue.text)) {
        final shrunk = MoneyEntry.toAmount(newValue.text, decimals: decimals);
        text = MoneyEntry.textFor(
          shrunk,
          decimals: decimals,
          optional: optional,
        );
      } else {
        return oldValue; // too many digits: ignore the keystroke
      }
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Wallet-style amount input: shows 0.00, digits enter from the right
/// (`6` -> 0.06, then `0` -> 0.60), backspace removes the last digit.
///
/// Used for every money field so they all behave the same. The currency symbol
/// comes from the app's settings.
class MoneyField extends ConsumerWidget {
  const MoneyField({
    super.key,
    required this.controller,
    this.label,
    this.hero = false,
    this.showLabel = true,
    this.errorText,
    this.helperText,
    this.onChanged,
    this.textInputAction,
    this.focusNode,
    this.autofocus = false,
  });

  final MoneyEditingController controller;

  /// Visible label (and the accessibility label). In [hero] mode it is only
  /// read by screen readers. Defaults to localized `fieldAmount`.
  final String? label;

  /// Large, borderless style for the main amount on the transaction form.
  final bool hero;

  /// Set to false when a heading above the field already names it: the label
  /// is then not drawn (no duplicate title) but is still read by screen readers.
  final bool showLabel;
  final String? errorText;
  final String? helperText;
  final ValueChanged<double?>? onChanged;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final effectiveLabel = label ?? l10n.fieldAmount;
    final symbol = ref.watch(moneyProvider.select((m) => m.symbol));
    final theme = Theme.of(context);
    final zero = MoneyEntry.format(0, decimals: controller.decimals);

    final heroStyle = TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.bold,
      letterSpacing: -0.5,
      color: theme.colorScheme.onSurface,
    );

    Widget? suffix() {
      if (hero) return null;
      if (!controller.allowNegative && !controller.optional) return null;
      return ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (controller.allowNegative) {
            return IconButton(
              tooltip: controller.isNegative
                  ? l10n.makePositive
                  : l10n.makeNegative,
              icon: const Icon(Icons.exposure),
              onPressed: () {
                controller.toggleSign();
                onChanged?.call(controller.amount);
              },
            );
          }
          if (controller.optional && controller.text.isNotEmpty) {
            return IconButton(
              tooltip: l10n.clearField(effectiveLabel),
              icon: const Icon(Icons.clear, size: 18),
              onPressed: () {
                controller.setAmount(null);
                onChanged?.call(null);
              },
            );
          }
          return const SizedBox.shrink();
        },
      );
    }

    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      keyboardType: TextInputType.numberWithOptions(
        signed: controller.allowNegative,
        decimal: false,
      ),
      textInputAction: textInputAction,
      textAlign: TextAlign.end,
      style: hero
          ? heroStyle
          : theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      inputFormatters: [
        MoneyInputFormatter(
          decimals: controller.decimals,
          allowNegative: controller.allowNegative,
          optional: controller.optional,
        ),
      ],
      // Digits always enter at the end, so there is nothing to select or paste
      // (a pasted "12" would otherwise silently become 0.12).
      enableInteractiveSelection: false,
      contextMenuBuilder: (_, _) => const SizedBox.shrink(),
      onTap: () => controller.selection = TextSelection.collapsed(
        offset: controller.text.length,
      ),
      onChanged: (_) => onChanged?.call(controller.amount),
      decoration: hero
          ? InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              fillColor: Colors.transparent,
              contentPadding: EdgeInsets.zero,
              prefixText: '$symbol ',
              prefixStyle: heroStyle.copyWith(color: theme.colorScheme.primary),
              hintText: zero,
              errorText: errorText,
              errorMaxLines: 3,
              helperText: helperText,
            )
          : InputDecoration(
              labelText: showLabel ? effectiveLabel : null,
              prefixText: '$symbol ',
              hintText: controller.optional ? zero : null,
              errorText: errorText,
              errorMaxLines: 3,
              helperText: helperText,
              suffixIcon: suffix(),
            ),
    );

    return (hero || !showLabel)
        ? Semantics(label: effectiveLabel, child: field)
        : field;
  }
}
