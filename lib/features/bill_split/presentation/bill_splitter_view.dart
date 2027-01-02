import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/bill_split/domain/bill_split.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/widgets/empty_state.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_progress_bar.dart';
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/l10n/locale_config.dart';

class BillSplitterView extends ConsumerWidget {
  const BillSplitterView({super.key});

  void _showNewBillDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _BillSplitFormSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final commands = ref.commands;
    final billSplits = ref.watch(billSplitsProvider);
    final money = ref.watch(moneyProvider);
    final theme = Theme.of(context);
    final isCupertino = theme.platform == TargetPlatform.iOS;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.billsTitle),
        actions: [
          if (isCupertino)
            IconButton(
              tooltip: l10n.billsNewTooltip,
              icon: const Icon(Icons.add),
              onPressed: () => _showNewBillDialog(context, ref),
            ),
        ],
      ),
      body: billSplits.isEmpty
          ? Padding(
              padding: context.scrollPadding(fab: !isCupertino),
              child: EmptyState(
                icon: Icons.pie_chart_outline,
                title: l10n.billsEmptyTitle,
                subtitle: l10n.billsEmptySubtitle,
                buttonText: l10n.billsSplitAction,
                onButtonPressed: () => _showNewBillDialog(context, ref),
              ),
            )
          : ListView.separated(
              padding: context.scrollPadding(fab: !isCupertino),
              itemCount: billSplits.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final bill = billSplits[index];
                final progress = bill.totalAmount > 0
                    ? (bill.totalCollected / bill.totalAmount).clamp(0.0, 1.0)
                    : 0.0;

                return AppCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  bill.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.billsSummary(
                                    money.format(bill.totalAmount),
                                    money.format(bill.totalCollected),
                                  ),
                                  semanticsLabel: money.hidden
                                      ? l10n.billsSummaryHiddenA11y
                                      : null,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.textTheme.bodySmall?.color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.actionDelete,
                            icon: const Icon(Icons.delete_outline, size: 20),
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final ok = await confirmDestructive(
                                context,
                                title: l10n.billsDeleteTitle,
                                message: l10n.billsDeleteMessage(bill.title),
                                confirmLabel: l10n.actionDelete,
                              );
                              if (!ok) return;
                              final saved = await commands.deleteBillSplit(
                                bill.id,
                              );
                              if (!saved) return;
                              showUndoSnackBar(
                                messenger,
                                l10n.billsDeleted,
                                () => commands.addBillSplit(bill),
                                actionLabel: l10n.actionUndo,
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      AppProgressBar(
                        value: progress,
                        color: bill.isSettled
                            ? context.incomeColor
                            : theme.colorScheme.primary,
                        semanticsLabel: l10n.billsCollectedA11y(bill.title),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.billsParticipantsLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...bill.participants.map((p) {
                        final secondaryColor =
                            Theme.of(context).brightness == Brightness.dark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: p.hasPaid
                                    ? l10n.billsMarkUnpaid(p.name)
                                    : l10n.billsMarkPaid(p.name),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: kMinInteractiveDimension,
                                  minHeight: kMinInteractiveDimension,
                                ),
                                onPressed: () => commands.toggleParticipantPaid(
                                  bill.id,
                                  p.id,
                                ),
                                icon: Icon(
                                  p.hasPaid
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  color: p.hasPaid
                                      ? context.incomeColor
                                      : secondaryColor,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  p.name,
                                  style: TextStyle(
                                    decoration: p.hasPaid
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: p.hasPaid ? secondaryColor : null,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              CurrencyText(
                                amount: p.amountOwed,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: p.hasPaid ? secondaryColor : null,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: isCupertino
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: l10n.billsSplitAction,
              child: const Icon(Icons.add),
              onPressed: () => _showNewBillDialog(context, ref),
            ),
    );
  }
}

class _BillSplitFormSheet extends ConsumerStatefulWidget {
  const _BillSplitFormSheet();

  @override
  ConsumerState<_BillSplitFormSheet> createState() =>
      _BillSplitFormSheetState();
}

class _BillSplitFormSheetState extends ConsumerState<_BillSplitFormSheet> {
  late final TextEditingController _titleController;
  late final MoneyEditingController _totalController;
  late final TextEditingController _namesController;
  String? _titleError;
  String? _totalError;
  String? _namesError;

  @override
  void initState() {
    super.initState();
    final decimals = ref.read(moneyProvider).decimals;
    _titleController = TextEditingController();
    _totalController = MoneyEditingController(decimals: decimals);
    _namesController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _totalController.dispose();
    _namesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final title = _titleController.text.trim();
    final total = _totalController.amount ?? 0.0;
    final rawNames = _namesController.text
        .split(RegExp(r'[,،、，]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final titleErr = title.isEmpty ? l10n.billsErrTitle : null;
    final totalErr = total <= 0 ? l10n.errAmountGtZero : null;
    final namesErr = rawNames.isEmpty ? l10n.billsErrNames : null;
    if (titleErr != null || totalErr != null || namesErr != null) {
      setState(() {
        _titleError = titleErr;
        _totalError = totalErr;
        _namesError = namesErr;
      });
      return;
    }

    final commands = ref.commands;
    final money = ref.read(moneyProvider);
    // Shares are computed in whole minor units so they always add up to total.
    final shares = Money.splitEvenly(
      total,
      rawNames.length,
      decimals: money.decimals,
    );
    final selfWord = l10n.billsSelfWord.toLowerCase();
    final participants = [
      for (var i = 0; i < rawNames.length; i++)
        BillParticipant(
          id: const Uuid().v4(),
          name: rawNames[i],
          amountOwed: shares[i],
          hasPaid:
              rawNames[i].toLowerCase() == 'me' ||
              rawNames[i].toLowerCase() == selfWord,
        ),
    ];

    final bill = BillSplit(
      id: '',
      title: title,
      totalAmount: total,
      createdAt: DateTime.now(),
      participants: participants,
      isSettled:
          participants.isNotEmpty && participants.every((p) => p.hasPaid),
    );

    final saved = await commands.addBillSplit(bill);
    if (saved && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: 20,
        end: 20,
        top: 8,
        bottom: context.sheetBottomPadding(),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.billsNewSheetTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              onChanged: (_) {
                if (_titleError != null) setState(() => _titleError = null);
              },
              decoration: InputDecoration(
                labelText: l10n.billsTitleLabel,
                hintText: l10n.billsTitleHint,
                errorText: _titleError,
              ),
            ),
            const SizedBox(height: 12),
            MoneyField(
              controller: _totalController,
              label: l10n.billsTotalLabel,
              errorText: _totalError,
              onChanged: (_) {
                if (_totalError != null) setState(() => _totalError = null);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _namesController,
              onChanged: (_) {
                if (_namesError != null) setState(() => _namesError = null);
              },
              decoration: InputDecoration(
                labelText: l10n.billsNamesLabel,
                hintText: l10n.billsNamesHint,
                errorText: _namesError,
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              onPressed: _save,
              child: Text(l10n.billsCreateButton),
            ),
          ],
        ),
      ),
    );
  }
}
