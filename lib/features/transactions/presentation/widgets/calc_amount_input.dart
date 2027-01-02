import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/utils/money_entry.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/features/transactions/domain/amount_expression.dart';
import 'package:coinpath/features/transactions/presentation/widgets/amount_expression_controller.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// The main amount of a transaction: wallet-style entry (digits enter from the
/// right) plus a small calculator.
///
///   12.50  [+]  3.00  [=]   ->  15.50
///
/// Tap an operator to commit the number and type the next one; the running
/// expression is shown above the field, "=" collapses it, and the undo button
/// steps back one operation.
class CalcAmountInput extends ConsumerStatefulWidget {
  final AmountExpressionController controller;
  final String currencySymbol;

  /// Called with the current total (0 while the calculation is invalid).
  final ValueChanged<double> onAmountChanged;

  /// Optional inline validation error displayed below the amount box.
  final String? errorText;

  /// Keyboard action for the underlying money field.
  final TextInputAction? textInputAction;

  /// Whether the underlying money field should request focus immediately.
  final bool autofocus;

  const CalcAmountInput({
    super.key,
    required this.controller,
    required this.currencySymbol,
    required this.onAmountChanged,
    this.errorText,
    this.textInputAction,
    this.autofocus = false,
  });

  @override
  ConsumerState<CalcAmountInput> createState() => _CalcAmountInputState();
}

class _CalcAmountInputState extends ConsumerState<CalcAmountInput> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(CalcAmountInput old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    // An invalid calculation reports 0, so the form refuses to save it.
    widget.onAmountChanged(widget.controller.total ?? 0);
  }

  String _fmt(double v) =>
      MoneyEntry.textFor(v, decimals: widget.controller.decimals);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final c = widget.controller;
    final total = c.total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: AppRadii.mdBorder,
            border: Border.all(
              color: widget.errorText != null
                  ? theme.colorScheme.error
                  : theme.colorScheme.primary.withAlpha(60),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (c.hasExpression)
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        label: l10n.calcCalculationA11y(
                          c.expression.describeSpoken(
                            _fmt,
                            opSpoken: (op) => op.localizedSpoken(l10n),
                          ),
                        ),
                        child: ExcludeSemantics(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              c.expression.describe(_fmt),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.textTheme.bodySmall?.color,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.calcRemoveLast,
                      icon: const Icon(Icons.backspace_outlined, size: 20),
                      onPressed: c.undoOperation,
                    ),
                  ],
                ),
              Row(
                children: [
                  Expanded(
                    child: MoneyField(
                      controller: c,
                      hero: true,
                      autofocus: widget.autofocus,
                      textInputAction:
                          widget.textInputAction ?? TextInputAction.next,
                      label: c.hasExpression
                          ? l10n.calcNextNumber
                          : l10n.fieldAmount,
                      onChanged: (_) {},
                    ),
                  ),
                  if (c.text != MoneyEntry.format(0, decimals: c.decimals) ||
                      c.hasExpression)
                    IconButton(
                      tooltip: l10n.calcClearAmount,
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: c.reset,
                    ),
                ],
              ),
              if (c.hasExpression) ...[
                const Divider(height: 16),
                Semantics(
                  liveRegion: true,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        l10n.calcResultPrefix,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerEnd,
                          child: total == null
                              ? Text(
                                  l10n.calcInvalid,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: theme.colorScheme.error,
                                  ),
                                )
                              : Text(
                                  total < 0
                                      ? '-${widget.currencySymbol}${_fmt(total.abs())}'
                                      : '${widget.currencySymbol}${_fmt(total)}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: (!c.allowNegative && total < 0)
                                        ? theme.colorScheme.error
                                        : context.incomeColor,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 12, right: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                widget.errorText!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final op in CalcOp.values)
                _chip(
                  op.symbol,
                  l10n.calcThenOp(op.localizedSpoken(l10n)),
                  () => c.pressOperator(op),
                  bold: true,
                ),
              if (c.hasExpression)
                _chip(
                  '=',
                  l10n.calcEqualsA11y,
                  (total == null || (!c.allowNegative && total < 0))
                      ? null
                      : () => c.equals(),
                  bold: true,
                ),
              const SizedBox(width: 4),
              for (final v in const [10, 50, 100, 500])
                _chip(
                  '+$v',
                  l10n.calcAddAmountA11y(v),
                  () => c.addAmount(v.toDouble()),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chip(
    String label,
    String semanticLabel,
    VoidCallback? onPressed, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 6),
      child: Semantics(
        label: semanticLabel,
        button: true,
        enabled: onPressed != null,
        excludeSemantics: true,
        onTap: onPressed,
        child: ActionChip(
          visualDensity: VisualDensity.compact,
          labelPadding: const EdgeInsets.symmetric(horizontal: 6),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          label: Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              fontSize: bold ? 16 : 14,
            ),
          ),
          onPressed: onPressed,
        ),
      ),
    );
  }
}
