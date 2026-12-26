import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/app/state/today.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/subscriptions/domain/subscription.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/widgets/empty_state.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_dropdown.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/core/widgets/compact_icon_button.dart';

class SubscriptionsView extends ConsumerStatefulWidget {
  const SubscriptionsView({super.key});

  @override
  ConsumerState<SubscriptionsView> createState() => _SubscriptionsViewState();
}

class _SubscriptionsViewState extends ConsumerState<SubscriptionsView> {
  final Set<String> _loggingIds = {};

  void _showAddEditSubscriptionDialog(
    BuildContext context, [
    Subscription? subToEdit,
  ]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _SubscriptionFormSheet(subToEdit: subToEdit),
    );
  }

  @override
  Widget build(BuildContext context) {
    final commands = ref.commands;
    final subscriptions = ref.watch(subscriptionsProvider);
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final today = ref.watch(todayProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscriptions & Bills'),
        actions: [
          IconButton(
            tooltip: 'Add Subscription',
            icon: const Icon(Icons.add),
            onPressed: () => _showAddEditSubscriptionDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Total Monthly Burn Rate Card
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF282C34), const Color(0xFF1E222A)]
                    : [const Color(0xFFF1F5F9), const Color(0xFFE2E8F0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.dividerColor.withAlpha(40)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly Burn Rate',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textTheme.bodySmall?.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: CurrencyText(
                          amount: subscriptions.monthlyCost,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: context.expenseColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: context.expenseColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${subscriptions.where((s) => s.isActive).length} Active',
                    style: TextStyle(
                      color: context.expenseColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: subscriptions.isEmpty
                ? EmptyState(
                    icon: Icons.subscriptions_outlined,
                    title: 'No Subscriptions',
                    subtitle: 'Track Netflix, Spotify, gym memberships, and renewal alerts in one place.',
                    buttonText: 'Add Subscription',
                    onButtonPressed: () =>
                        _showAddEditSubscriptionDialog(context),
                  )
                : ListView.separated(
                    padding: context.scrollPadding(
                      top: 0,
                      bottom: 0,
                      fab: true,
                    ),
                    itemCount: subscriptions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final sub = subscriptions[index];
                      final daysLeft = sub.daysUntilRenewalFrom(today);
                      final isLogging = _loggingIds.contains(sub.id);
                      final hasBadAccount = !accounts.any(
                        (a) => a.id == sub.accountId,
                      );
                      final matchedCat = categories
                          .where((c) => c.id == sub.categoryId)
                          .firstOrNull;
                      final hasBadCategory =
                          matchedCat == null || matchedCat.isIncome;
                      final hasBrokenRef = hasBadAccount || hasBadCategory;
                      final paidThisCycle = sub.isPaidForCurrentCycle(today);

                      return AppCard(
                        onTap: () =>
                            _showAddEditSubscriptionDialog(context, sub),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      (sub.isActive
                                              ? theme.colorScheme.primary
                                              : Colors.grey)
                                          .withAlpha(35),
                                  child: Icon(
                                    Icons.repeat,
                                    color: sub.isActive
                                        ? theme.colorScheme.primary
                                        : Colors.grey,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        sub.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${sub.cycle.displayName} • ${daysLeft == 0
                                            ? 'Due today'
                                            : daysLeft == 1
                                            ? 'Due tomorrow'
                                            : 'Due in $daysLeft days'} (${DateText.shortDate(sub.nextBillingDateFrom(today))})',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color:
                                              theme.textTheme.bodySmall?.color,
                                        ),
                                      ),
                                      if (paidThisCycle && !hasBrokenRef) ...[
                                        const SizedBox(height: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: context.incomeColor
                                                .withAlpha(25),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            'Paid for this cycle',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: context.incomeColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                      if (hasBrokenRef) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          'Needs attention: missing account or expense category. Tap to fix.',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: context.warningColor,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Flexible(
                                  flex: 0,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerRight,
                                    child: CurrencyText(
                                      amount: sub.amount,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              alignment: WrapAlignment.end,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 4,
                              runSpacing: 4,
                              children: [
                                Semantics(
                                  label: '${sub.name} active',
                                  child: Switch(
                                    value: sub.isActive,
                                    onChanged: (_) =>
                                        commands.toggleSubscription(sub.id),
                                  ),
                                ),
                                CompactIconButton(
                                  tooltip: !sub.isActive
                                      ? 'Paused subscription cannot be logged'
                                      : hasBrokenRef
                                      ? 'Fix missing account or category first'
                                      : 'Log this payment as an expense',
                                  icon: Icons.check_circle_outline,
                                  onPressed: (!sub.isActive || isLogging)
                                      ? null
                                      : () async {
                                          if (hasBrokenRef) {
                                            _showAddEditSubscriptionDialog(
                                              context,
                                              sub,
                                            );
                                            return;
                                          }
                                          final messenger =
                                              ScaffoldMessenger.of(context);
                                          if (paidThisCycle) {
                                            final logAnyway = await confirmAction(
                                              context,
                                              title: 'Log again?',
                                              message:
                                                  '"${sub.name}" was already logged for this billing cycle. Log another payment?',
                                              confirmLabel: 'Log anyway',
                                            );
                                            if (!logAnyway) return;
                                          }
                                          if (!mounted) return;
                                          setState(
                                            () => _loggingIds.add(sub.id),
                                          );
                                          try {
                                            final result = await commands
                                                .logSubscriptionPayment(sub);
                                            if (!result.ok) {
                                              showNotice(
                                                messenger,
                                                result.error ??
                                                    'Could not log this subscription payment.',
                                                kind: NoticeKind.error,
                                              );
                                              return;
                                            }
                                            final tx = result.transaction!;
                                            final prev =
                                                result.previousSubscription!;
                                            showUndoSnackBar(
                                              messenger,
                                              'Logged ${sub.name} as an expense',
                                              () => commands
                                                  .undoSubscriptionPayment(
                                                    tx.id,
                                                    prev,
                                                  ),
                                            );
                                          } finally {
                                            if (mounted) {
                                              setState(
                                                () =>
                                                    _loggingIds.remove(sub.id),
                                              );
                                            }
                                          }
                                        },
                                ),
                                CompactIconButton(
                                  tooltip: 'Delete',
                                  icon: Icons.delete_outline,
                                  onPressed: () async {
                                    final messenger = ScaffoldMessenger.of(
                                      context,
                                    );
                                    final ok = await confirmDestructive(
                                      context,
                                      title: 'Delete subscription?',
                                      message:
                                          '"${sub.name}" will stop being tracked.',
                                    );
                                    if (!ok) return;
                                    await commands.deleteSubscription(sub.id);
                                    showUndoSnackBar(
                                      messenger,
                                      'Subscription deleted',
                                      () => commands.addSubscription(sub),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Add Subscription',
        child: const Icon(Icons.add),
        onPressed: () => _showAddEditSubscriptionDialog(context),
      ),
    );
  }
}

class _SubscriptionFormSheet extends ConsumerStatefulWidget {
  const _SubscriptionFormSheet({this.subToEdit});

  final Subscription? subToEdit;

  @override
  ConsumerState<_SubscriptionFormSheet> createState() =>
      _SubscriptionFormSheetState();
}

class _SubscriptionFormSheetState
    extends ConsumerState<_SubscriptionFormSheet> {
  late final TextEditingController _nameController;
  late final MoneyEditingController _amountController;
  late BillingCycle _selectedCycle;
  late int _billingDay;
  late int _billingMonth;
  String? _accountId;
  String? _categoryId;
  String? _nameError;
  String? _amountError;

  @override
  void initState() {
    super.initState();
    final edit = widget.subToEdit;
    final decimals = ref.read(moneyProvider).decimals;
    final accounts = ref.read(accountsProvider);
    final categories = ref.read(categoriesProvider);
    _nameController = TextEditingController(text: edit?.name ?? '');
    _amountController = MoneyEditingController(
      amount: edit?.amount,
      decimals: decimals,
    );
    _selectedCycle = edit?.cycle ?? BillingCycle.monthly;
    _billingDay = edit?.billingDay ?? 1;
    _billingMonth = edit?.billingMonth ?? DateTime.now().month;
    _accountId = edit != null
        ? (accounts.any((a) => a.id == edit.accountId) ? edit.accountId : null)
        : (accounts.isNotEmpty ? accounts.first.id : null);
    final expenseCats = categories.where((c) => !c.isIncome).toList();
    final defaultCat = expenseCats.isNotEmpty
        ? expenseCats.first.id
        : (categories.isNotEmpty ? categories.first.id : null);
    _categoryId = edit != null
        ? (expenseCats.any((c) => c.id == edit.categoryId)
              ? edit.categoryId
              : defaultCat)
        : defaultCat;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final amt = _amountController.amount ?? 0.0;
    final nameErr = name.isEmpty ? 'Please enter a service name' : null;
    final amtErr = amt <= 0 ? 'Enter an amount greater than 0' : null;
    if (nameErr != null || amtErr != null) {
      setState(() {
        _nameError = nameErr;
        _amountError = amtErr;
      });
      return;
    }

    final edit = widget.subToEdit;
    final accounts = ref.read(accountsProvider);
    final categories = ref.read(categoriesProvider);
    final sub = Subscription(
      id: edit?.id ?? '',
      name: name,
      amount: amt,
      cycle: _selectedCycle,
      billingDay: _billingDay,
      billingMonth: _selectedCycle == BillingCycle.yearly
          ? _billingMonth
          : null,
      categoryId:
          _categoryId ??
          (categories.isEmpty
              ? 'cat_general'
              : categories
                    .firstWhere(
                      (c) => !c.isIncome,
                      orElse: () => categories.first,
                    )
                    .id),
      accountId:
          _accountId ??
          (accounts.isNotEmpty ? accounts.first.id : 'acc_default'),
      isActive: edit?.isActive ?? true,
      iconName: edit?.iconName,
      lastPaidDate: edit?.lastPaidDate,
    );

    final commands = ref.commands;
    if (edit != null) {
      await commands.updateSubscription(sub);
    } else {
      await commands.addSubscription(sub);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.subToEdit;
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final expenseCategories = categories.where((c) => !c.isIncome).toList();
    final catChoices = expenseCategories.isNotEmpty
        ? expenseCategories
        : categories;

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
            Text(
              edit != null ? 'Edit Subscription' : 'New Subscription',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              decoration: InputDecoration(
                labelText: 'Service Name',
                hintText: 'e.g. Netflix, Spotify, Gym, iCloud',
                errorText: _nameError,
              ),
            ),
            const SizedBox(height: 12),
            MoneyField(
              controller: _amountController,
              label: 'Amount',
              errorText: _amountError,
              onChanged: (_) {
                if (_amountError != null) setState(() => _amountError = null);
              },
            ),
            const SizedBox(height: 16),
            if (accounts.isNotEmpty) ...[
              const Text(
                'Account',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 8),
              AppDropdown<String>(
                semanticLabel: 'Account',
                value: accounts.any((a) => a.id == _accountId)
                    ? _accountId
                    : null,
                items: [
                  for (final a in accounts)
                    AppDropdownItem(
                      value: a.id,
                      label: a.name,
                      icon: AppIcons.resolve(a.iconCode),
                      color: Color(a.colorValue),
                    ),
                ],
                onChanged: (id) => setState(() => _accountId = id),
              ),
              const SizedBox(height: 16),
            ],
            if (catChoices.isNotEmpty) ...[
              const Text(
                'Category',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 8),
              AppDropdown<String>(
                semanticLabel: 'Category',
                value: catChoices.any((c) => c.id == _categoryId)
                    ? _categoryId
                    : null,
                items: [
                  for (final c in catChoices)
                    AppDropdownItem(
                      value: c.id,
                      label: c.name,
                      icon: AppIcons.resolve(c.iconCode),
                      color: Color(c.colorValue),
                    ),
                ],
                onChanged: (id) => setState(() => _categoryId = id),
              ),
              const SizedBox(height: 16),
            ],
            const Text(
              'Billing Cycle',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            SegmentedButton<BillingCycle>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
              segments: BillingCycle.values
                  .map(
                    (c) => ButtonSegment(value: c, label: Text(c.displayName)),
                  )
                  .toList(),
              selected: {_selectedCycle},
              onSelectionChanged: (set) =>
                  setState(() => _selectedCycle = set.first),
            ),
            const SizedBox(height: 16),
            Text(
              'Billing Day of Month: $_billingDay',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            Slider(
              value: _billingDay.toDouble(),
              min: 1,
              max: 31,
              divisions: 30,
              label: '$_billingDay',
              semanticFormatterCallback: (v) =>
                  'Billing day ${v.round()} of the month',
              onChanged: (val) => setState(() => _billingDay = val.round()),
            ),
            if (_selectedCycle == BillingCycle.yearly) ...[
              const SizedBox(height: 8),
              const Text(
                'Billing Month',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              AppDropdown<int>(
                semanticLabel: 'Billing month',
                value: _billingMonth,
                items: [
                  for (var m = 1; m <= 12; m++)
                    AppDropdownItem(
                      value: m,
                      label: DateText.monthLong(DateTime(2000, m)),
                    ),
                ],
                onChanged: (m) => setState(() => _billingMonth = m),
              ),
            ],
            const SizedBox(height: 20),
            PrimaryButton(
              onPressed: _save,
              child: Text(
                edit != null ? 'Update Subscription' : 'Add Subscription',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
