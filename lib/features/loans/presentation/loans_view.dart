import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/loans/domain/loan.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/widgets/empty_state.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_progress_bar.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/form_sheet.dart';
import 'package:coinpath/core/widgets/primary_button.dart';

class LoansView extends ConsumerStatefulWidget {
  const LoansView({super.key});

  @override
  ConsumerState<LoansView> createState() => _LoansViewState();
}

class _LoansViewState extends ConsumerState<LoansView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddLoanDialog(
    BuildContext context,
    WidgetRef ref,
    LoanType initialType,
  ) {
    final commands = ref.commands;
    final money = ref.read(moneyProvider);
    final nameController = TextEditingController();
    final amountController = MoneyEditingController(decimals: money.decimals);
    final noteController = TextEditingController();
    DateTime? dueDate = DateTime.now().add(const Duration(days: 30));
    LoanType type = initialType;

    showFormSheet(
      context,
      builder: (ctx, setModalState) => [
        const Text(
          'New Loan / Debt',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        SegmentedButton<LoanType>(
          showSelectedIcon:
              false, // no checkmark: the selected segment is shown by its fill
          style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
          segments: const [
            ButtonSegment(
              value: LoanType.lent,
              label: Text('I Lent (They owe me)'),
            ),
            ButtonSegment(
              value: LoanType.borrowed,
              label: Text('I Borrowed (I owe)'),
            ),
          ],
          selected: {type},
          onSelectionChanged: (set) => setModalState(() => type = set.first),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Contact Name',
            hintText: 'e.g. John Doe, Alex, Mom',
          ),
        ),
        const SizedBox(height: 12),
        MoneyField(controller: amountController, label: 'Amount'),
        const SizedBox(height: 12),
        TextField(
          controller: noteController,
          decoration: const InputDecoration(
            labelText: 'Notes / Reason (optional)',
          ),
        ),
        const SizedBox(height: 16),
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: dueDate ?? DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime(2035),
            );
            if (picked != null) setModalState(() => dueDate = picked);
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, size: 18),
                const SizedBox(width: 10),
                Text(
                  dueDate != null
                      ? 'Due: ${DateText.date(dueDate!)}'
                      : 'Select Due Date',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          onPressed: () async {
            final name = nameController.text.trim();
            final amt = amountController.amount ?? 0.0;
            if (name.isEmpty || amt <= 0) return;

            final loan = LoanItem(
              id: '',
              contactName: name,
              amount: amt,
              remainingAmount: amt,
              type: type,
              dueDate: dueDate,
              note: noteController.text.trim(),
            );
            await commands.addLoan(loan);
            if (ctx.mounted) Navigator.pop(ctx);
          },
          child: const Text('Add Loan'),
        ),
      ],
    );
  }

  void _showRecordPaymentDialog(
    BuildContext context,
    WidgetRef ref,
    LoanItem loan,
  ) {
    final commands = ref.commands;
    final money = ref.read(moneyProvider);
    final amountController = MoneyEditingController(
      amount: loan.remainingAmount,
      decimals: money.decimals,
    );
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Record Payment (${loan.contactName})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MoneyField(controller: amountController, label: 'Payment amount'),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: 'Note (e.g. Venmo, Cash)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final amt = amountController.amount ?? 0.0;
              if (amt > 0) {
                commands.recordLoanPayment(
                  loan.id,
                  amt,
                  noteController.text.trim(),
                );
                Navigator.pop(ctx);
                if (amt > loan.remainingAmount) {
                  showNotice(
                    ScaffoldMessenger.of(context),
                    'Recorded ${money.format(loan.remainingAmount)}, the amount still owed.',
                    kind: NoticeKind.info,
                  );
                }
              }
            },
            child: const Text('Confirm Payment'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loans = ref.watch(loansProvider);
    final theme = Theme.of(context);

    final lentList = loans.where((l) => l.type == LoanType.lent).toList();
    final borrowedList = loans
        .where((l) => l.type == LoanType.borrowed)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Loans & Shared Money'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Lent (${lentList.where((l) => !l.isSettled).length})'),
            Tab(
              text:
                  'Borrowed (${borrowedList.where((l) => !l.isSettled).length})',
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Add Loan',
            icon: const Icon(Icons.add),
            onPressed: () => _showAddLoanDialog(
              context,
              ref,
              _tabController.index == 0 ? LoanType.lent : LoanType.borrowed,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary Header
          AppCard(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text('They Owe Me', style: TextStyle(fontSize: 11)),
                      const SizedBox(height: 4),
                      CurrencyText(
                        amount: loans.outstanding(LoanType.lent),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: context.incomeColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 35,
                  color: theme.dividerColor.withAlpha(50),
                ),
                Expanded(
                  child: Column(
                    children: [
                      const Text('I Owe Them', style: TextStyle(fontSize: 11)),
                      const SizedBox(height: 4),
                      CurrencyText(
                        amount: loans.outstanding(LoanType.borrowed),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: context.expenseColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildLoansList(context, ref, lentList, isLent: true),
                _buildLoansList(context, ref, borrowedList, isLent: false),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Add Loan',
        child: const Icon(Icons.add),
        onPressed: () => _showAddLoanDialog(
          context,
          ref,
          _tabController.index == 0 ? LoanType.lent : LoanType.borrowed,
        ),
      ),
    );
  }

  Widget _buildLoansList(
    BuildContext context,
    WidgetRef ref,
    List<LoanItem> list, {
    required bool isLent,
  }) {
    final commands = ref.commands;
    final money = ref.watch(moneyProvider);
    final theme = Theme.of(context);

    if (list.isEmpty) {
      return EmptyState(
        icon: Icons.handshake_outlined,
        title: isLent ? 'No Lent Money' : 'No Borrowed Money',
        subtitle: isLent
            ? 'Keep track of money lent to friends or coworkers.'
            : 'Keep track of money you borrowed.',
        buttonText: isLent ? 'Log Lent Money' : 'Log Borrowed Money',
        onButtonPressed: () => _showAddLoanDialog(
          context,
          ref,
          isLent ? LoanType.lent : LoanType.borrowed,
        ),
      );
    }

    return ListView.separated(
      padding: context.scrollPadding(top: 8, bottom: 8, fab: true),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final loan = list[index];
        final isSettled = loan.isSettled;
        final progress = loan.amount > 0
            ? (loan.paidAmount / loan.amount).clamp(0.0, 1.0)
            : 0.0;

        return AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            (isSettled
                                    ? Colors.grey
                                    : (isLent
                                          ? context.incomeColor
                                          : context.expenseColor))
                                .withAlpha(35),
                        child: Icon(
                          isSettled
                              ? Icons.check
                              : (isLent
                                    ? Icons.arrow_upward
                                    : Icons.arrow_downward),
                          color: isSettled
                              ? Colors.grey
                              : (isLent
                                    ? context.incomeColor
                                    : context.expenseColor),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loan.contactName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          if (loan.dueDate != null)
                            Text(
                              'Due ${DateText.date(loan.dueDate!)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.textTheme.bodySmall?.color,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      CurrencyText(
                        amount: loan.remainingAmount,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: isSettled
                              ? Colors.grey
                              : (isLent
                                    ? context.incomeColor
                                    : context.expenseColor),
                        ),
                      ),
                      Text(
                        isSettled
                            ? 'Settled'
                            : 'Remaining of ${money.format(loan.amount)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AppProgressBar(
                value: progress,
                color: isSettled
                    ? Colors.grey
                    : (isLent ? context.incomeColor : context.expenseColor),
                semanticsLabel: 'Repayment progress with ${loan.contactName}',
                height: 6,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    tooltip: 'Delete',
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final ok = await confirmDestructive(
                        context,
                        title: 'Delete this loan?',
                        message:
                            'The loan with ${loan.contactName} and its payment history will be removed.',
                      );
                      if (!ok) return;
                      await commands.deleteLoan(loan.id);
                      showUndoSnackBar(
                        messenger,
                        'Loan deleted',
                        () => commands.addLoan(loan),
                      );
                    },
                  ),
                  if (!isSettled) ...[
                    const SizedBox(width: 8),
                    FilledButton.tonal(
                      onPressed: () =>
                          _showRecordPaymentDialog(context, ref, loan),
                      child: const Text('Record Payment'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
