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
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/l10n/locale_config.dart';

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
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddLoanSheet(initialType: initialType),
    );
  }

  void _showRecordPaymentDialog(
    BuildContext context,
    WidgetRef ref,
    LoanItem loan,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    showDialog<void>(
      context: context,
      builder: (_) => _RecordPaymentDialog(loan: loan, messenger: messenger),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loans = ref.watch(loansProvider);
    final theme = Theme.of(context);
    final isCupertino = theme.platform == TargetPlatform.iOS;

    final lentList = loans.where((l) => l.type == LoanType.lent).toList();
    final borrowedList = loans
        .where((l) => l.type == LoanType.borrowed)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.loansTitle),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              text: l10n.loansTabLent(
                lentList.where((l) => !l.isSettled).length,
              ),
            ),
            Tab(
              text: l10n.loansTabBorrowed(
                borrowedList.where((l) => !l.isSettled).length,
              ),
            ),
          ],
        ),
        actions: [
          if (isCupertino)
            IconButton(
              tooltip: l10n.loansAddTooltip,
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
          AppCard(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        l10n.loansTheyOweMe,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: CurrencyText(
                          amount: loans.outstanding(LoanType.lent),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: context.incomeColor,
                          ),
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
                      Text(
                        l10n.loansIOweThem,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: CurrencyText(
                          amount: loans.outstanding(LoanType.borrowed),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: context.expenseColor,
                          ),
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
      floatingActionButton: isCupertino
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: l10n.loansAddTooltip,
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
    final l10n = context.l10n;
    final tag = context.activeLanguageTag;
    final commands = ref.commands;
    final money = ref.watch(moneyProvider);
    final theme = Theme.of(context);
    final isCupertino = theme.platform == TargetPlatform.iOS;

    if (list.isEmpty) {
      return Padding(
        padding: context.scrollPadding(top: 8, bottom: 8, fab: !isCupertino),
        child: EmptyState(
          icon: Icons.handshake_outlined,
          title: isLent
              ? l10n.loansEmptyLentTitle
              : l10n.loansEmptyBorrowedTitle,
          subtitle: isLent
              ? l10n.loansEmptyLentSub
              : l10n.loansEmptyBorrowedSub,
          buttonText: isLent ? l10n.loansLogLent : l10n.loansLogBorrowed,
          onButtonPressed: () => _showAddLoanDialog(
            context,
            ref,
            isLent ? LoanType.lent : LoanType.borrowed,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: context.scrollPadding(top: 8, bottom: 8, fab: !isCupertino),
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
                  Expanded(
                    child: Row(
                      children: [
                        Builder(
                          builder: (context) {
                            final isDark =
                                Theme.of(context).brightness == Brightness.dark;
                            final loanTint = isSettled
                                ? (isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary)
                                : (isLent
                                      ? context.incomeColor
                                      : context.expenseColor);
                            return CircleAvatar(
                              backgroundColor: loanTint.withAlpha(35),
                              child: Icon(
                                isSettled
                                    ? Icons.check
                                    : (isLent
                                          ? Icons.arrow_upward
                                          : Icons.arrow_downward),
                                color: AppColors.iconOnTint(
                                  loanTint,
                                  isDark: isDark,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                loan.contactName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              if (loan.dueDate != null)
                                Text(
                                  l10n.loansDueDatePrefix(
                                    DateText.date(loan.dueDate!, locale: tag),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.textTheme.bodySmall?.color,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 0,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerEnd,
                            child: CurrencyText(
                              amount: loan.remainingAmount,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: isSettled
                                    ? (Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.lightTextSecondary)
                                    : (isLent
                                          ? context.incomeColor
                                          : context.expenseColor),
                              ),
                            ),
                          ),
                          Text(
                            isSettled
                                ? l10n.loansSettled
                                : l10n.loansRemainingOf(
                                    money.format(loan.amount),
                                  ),
                            semanticsLabel: (!isSettled && money.hidden)
                                ? l10n.loansRemainingHiddenA11y
                                : null,
                            textAlign: TextAlign.end,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.textTheme.bodySmall?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: MaterialLocalizations.of(context).showMenuTooltip,
                    icon: const Icon(Icons.more_vert, size: 20),
                    onSelected: (value) async {
                      if (value != 'delete') return;
                      final messenger = ScaffoldMessenger.of(context);
                      final ok = await confirmDestructive(
                        context,
                        title: l10n.loansDeleteTitle,
                        message: l10n.loansDeleteMessage(loan.contactName),
                        confirmLabel: l10n.actionDelete,
                      );
                      if (!ok) return;
                      final saved = await commands.deleteLoan(loan.id);
                      if (!saved) return;
                      showUndoSnackBar(
                        messenger,
                        l10n.loansDeleted,
                        () => commands.addLoan(loan),
                        actionLabel: l10n.actionUndo,
                      );
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: context.expenseColor,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              l10n.actionDelete,
                              style: TextStyle(color: context.expenseColor),
                            ),
                          ],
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
                    ? (Theme.of(context).brightness == Brightness.dark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary)
                    : (isLent ? context.incomeColor : context.expenseColor),
                semanticsLabel: l10n.loansRepaymentA11y(loan.contactName),
                height: 6,
              ),
              if (!isSettled) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.tonal(
                    onPressed: () =>
                        _showRecordPaymentDialog(context, ref, loan),
                    child: Text(l10n.loansRecordPayment),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _AddLoanSheet extends ConsumerStatefulWidget {
  const _AddLoanSheet({required this.initialType});

  final LoanType initialType;

  @override
  ConsumerState<_AddLoanSheet> createState() => _AddLoanSheetState();
}

class _AddLoanSheetState extends ConsumerState<_AddLoanSheet> {
  late final TextEditingController _nameController;
  late final MoneyEditingController _amountController;
  late final TextEditingController _noteController;
  late LoanType _type;
  DateTime? _dueDate;
  String? _nameError;
  String? _amountError;

  @override
  void initState() {
    super.initState();
    final decimals = ref.read(moneyProvider).decimals;
    _nameController = TextEditingController();
    _amountController = MoneyEditingController(decimals: decimals);
    _noteController = TextEditingController();
    _type = widget.initialType;
    _dueDate = DateTime.now().add(const Duration(days: 30));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    final amt = _amountController.amount ?? 0.0;
    final nameErr = name.isEmpty ? l10n.loansErrContact : null;
    final amtErr = amt <= 0 ? l10n.errAmountGtZero : null;
    if (nameErr != null || amtErr != null) {
      setState(() {
        _nameError = nameErr;
        _amountError = amtErr;
      });
      return;
    }

    final loan = LoanItem(
      id: '',
      contactName: name,
      amount: amt,
      remainingAmount: amt,
      type: _type,
      dueDate: _dueDate,
      note: _noteController.text.trim(),
    );
    final saved = await ref.commands.addLoan(loan);
    if (saved && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tag = context.activeLanguageTag;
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
              l10n.loansNewTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SegmentedButton<LoanType>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
              segments: [
                ButtonSegment(
                  value: LoanType.lent,
                  label: Text(
                    l10n.loansSegLent,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ButtonSegment(
                  value: LoanType.borrowed,
                  label: Text(
                    l10n.loansSegBorrowed,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (set) => setState(() => _type = set.first),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              decoration: InputDecoration(
                labelText: l10n.loansContactName,
                hintText: l10n.loansContactHint,
                errorText: _nameError,
              ),
            ),
            const SizedBox(height: 12),
            MoneyField(
              controller: _amountController,
              label: l10n.fieldAmount,
              errorText: _amountError,
              onChanged: (_) {
                if (_amountError != null) setState(() => _amountError = null);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(labelText: l10n.loansNotesReason),
            ),
            const SizedBox(height: 16),
            Material(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      button: true,
                      label: _dueDate != null
                          ? l10n.loansDueDateA11y(
                              DateText.date(_dueDate!, locale: tag),
                            )
                          : l10n.loansSelectDueDate,
                      excludeSemantics: true,
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _dueDate ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (picked != null && mounted) {
                            setState(() => _dueDate = picked);
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 18),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _dueDate != null
                                      ? l10n.loansDueLabel(
                                          DateText.date(_dueDate!, locale: tag),
                                        )
                                      : l10n.loansSelectDueDate,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_dueDate != null)
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      tooltip: l10n.clearField(l10n.loansSelectDueDate),
                      onPressed: () => setState(() => _dueDate = null),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(onPressed: _save, child: Text(l10n.loansAddTooltip)),
          ],
        ),
      ),
    );
  }
}

class _RecordPaymentDialog extends ConsumerStatefulWidget {
  const _RecordPaymentDialog({required this.loan, required this.messenger});

  final LoanItem loan;
  final ScaffoldMessengerState messenger;

  @override
  ConsumerState<_RecordPaymentDialog> createState() =>
      _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends ConsumerState<_RecordPaymentDialog> {
  late final MoneyEditingController _amountController;
  late final TextEditingController _noteController;
  String? _amountError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _amountController = MoneyEditingController(
      amount: widget.loan.remainingAmount,
      decimals: ref.read(moneyProvider).decimals,
    );
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final l10n = context.l10n;
    final amt = _amountController.amount ?? 0.0;
    if (amt <= 0) {
      setState(() => _amountError = l10n.errAmountGtZero);
      return;
    }
    final commands = ref.commands;
    final money = ref.read(moneyProvider);
    setState(() => _saving = true);
    try {
      final saved = await commands.recordLoanPayment(
        widget.loan.id,
        amt,
        _noteController.text.trim(),
      );
      if (!saved) return;
      if (mounted) Navigator.pop(context);
      if (amt > widget.loan.remainingAmount) {
        showNotice(
          widget.messenger,
          l10n.loansCappedNotice(money.format(widget.loan.remainingAmount)),
          kind: NoticeKind.info,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.loansRecordTitle(widget.loan.contactName)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MoneyField(
            controller: _amountController,
            label: l10n.loansPaymentAmount,
            errorText: _amountError,
            onChanged: (_) {
              if (_amountError != null) setState(() => _amountError = null);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            decoration: InputDecoration(labelText: l10n.loansPaymentNoteHint),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(l10n.loansConfirmPayment),
        ),
      ],
    );
  }
}
