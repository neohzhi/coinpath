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

class BillSplitterView extends ConsumerWidget {
  const BillSplitterView({super.key});

  void _showNewBillDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _BillSplitFormSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commands = ref.commands;
    final billSplits = ref.watch(billSplitsProvider);
    final money = ref.watch(moneyProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bill Splitter'),
        actions: [
          IconButton(
            tooltip: 'New Bill Split',
            icon: const Icon(Icons.add),
            onPressed: () => _showNewBillDialog(context, ref),
          ),
        ],
      ),
      body: billSplits.isEmpty
          ? EmptyState(
              icon: Icons.pie_chart_outline,
              title: 'No Shared Bills',
              subtitle: 'Split restaurant checks, group trips, and groceries with friends.',
              buttonText: 'Split a Bill',
              onButtonPressed: () => _showNewBillDialog(context, ref),
            )
          : ListView.separated(
              padding: context.scrollPadding(fab: true),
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
                                  'Total: ${money.format(bill.totalAmount)} • Collected: ${money.format(bill.totalCollected)}',
                                  semanticsLabel: money.hidden
                                      ? 'Total: amount hidden, Collected: amount hidden'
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
                            tooltip: 'Delete',
                            icon: const Icon(Icons.delete_outline, size: 20),
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final ok = await confirmDestructive(
                                context,
                                title: 'Delete this bill?',
                                message:
                                    '"${bill.title}" and its payment status will be removed.',
                              );
                              if (!ok) return;
                              await commands.deleteBillSplit(bill.id);
                              showUndoSnackBar(
                                messenger,
                                'Bill deleted',
                                () => commands.addBillSplit(bill),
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
                        semanticsLabel: '${bill.title} collected',
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Participants:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...bill.participants.map((p) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: p.hasPaid
                                    ? 'Mark ${p.name} as unpaid'
                                    : 'Mark ${p.name} as paid',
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
                                      : Colors.grey,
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
                                    color: p.hasPaid ? Colors.grey : null,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              CurrencyText(
                                amount: p.amountOwed,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: p.hasPaid ? Colors.grey : null,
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
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Split a Bill',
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
    final title = _titleController.text.trim();
    final total = _totalController.amount ?? 0.0;
    final rawNames = _namesController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final titleErr = title.isEmpty ? 'Please enter a bill title' : null;
    final totalErr = total <= 0 ? 'Enter an amount greater than 0' : null;
    final namesErr = rawNames.isEmpty ? 'Enter at least one participant' : null;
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
    final participants = [
      for (var i = 0; i < rawNames.length; i++)
        BillParticipant(
          id: const Uuid().v4(),
          name: rawNames[i],
          amountOwed: shares[i],
          hasPaid: rawNames[i].toLowerCase() == 'me',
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

    await commands.addBillSplit(bill);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: context.sheetBottomPadding(),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Split a New Bill',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              onChanged: (_) {
                if (_titleError != null) setState(() => _titleError = null);
              },
              decoration: InputDecoration(
                labelText: 'Bill Title',
                hintText: 'e.g. Dinner with Friends, Airbnb, Road Trip',
                errorText: _titleError,
              ),
            ),
            const SizedBox(height: 12),
            MoneyField(
              controller: _totalController,
              label: 'Total bill',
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
                labelText: 'Participants (comma-separated)',
                hintText: 'e.g. Alex, Maria, David, Me',
                errorText: _namesError,
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              onPressed: _save,
              child: const Text('Split Evenly & Create'),
            ),
          ],
        ),
      ),
    );
  }
}
