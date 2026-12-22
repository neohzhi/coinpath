import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/app/state/ledger_math.dart';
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
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/app_dropdown.dart';
import 'package:coinpath/core/widgets/form_sheet.dart';
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/core/widgets/compact_icon_button.dart';

class SubscriptionsView extends ConsumerWidget {
  const SubscriptionsView({super.key});

  void _showAddEditSubscriptionDialog(
    BuildContext context,
    WidgetRef ref, [
    Subscription? subToEdit,
  ]) {
    final commands = ref.commands;
    final accounts = ref.read(accountsProvider);
    final categories = ref.read(categoriesProvider);
    final money = ref.read(moneyProvider);
    final nameController = TextEditingController(text: subToEdit?.name ?? '');
    final amountController = MoneyEditingController(
      amount: subToEdit?.amount,
      decimals: money.decimals,
    );
    BillingCycle selectedCycle = subToEdit?.cycle ?? BillingCycle.monthly;
    int billingDay = subToEdit?.billingDay ?? 1;
    int billingMonth = subToEdit?.billingMonth ?? DateTime.now().month;

    showFormSheet(
      context,
      builder: (ctx, setModalState) => [
        Text(
          subToEdit != null ? 'Edit Subscription' : 'New Subscription',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Service Name',
            hintText: 'e.g. Netflix, Spotify, Gym, iCloud',
          ),
        ),
        const SizedBox(height: 12),
        MoneyField(controller: amountController, label: 'Amount'),
        const SizedBox(height: 16),
        const Text(
          'Billing Cycle',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        SegmentedButton<BillingCycle>(
          showSelectedIcon:
              false, // no checkmark: the selected segment is shown by its fill
          style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
          segments: BillingCycle.values
              .map((c) => ButtonSegment(value: c, label: Text(c.displayName)))
              .toList(),
          selected: {selectedCycle},
          onSelectionChanged: (set) =>
              setModalState(() => selectedCycle = set.first),
        ),
        const SizedBox(height: 16),
        Text(
          'Billing Day of Month: $billingDay',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        Slider(
          value: billingDay.toDouble(),
          min: 1,
          max: 31,
          divisions: 30,
          label: '$billingDay',
          semanticFormatterCallback: (v) =>
              'Billing day ${v.round()} of the month',
          onChanged: (val) => setModalState(() => billingDay = val.round()),
        ),
        if (selectedCycle == BillingCycle.yearly) ...[
          const SizedBox(height: 8),
          const Text(
            'Billing Month',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          AppDropdown<int>(
            semanticLabel: 'Billing month',
            value: billingMonth,
            items: [
              for (var m = 1; m <= 12; m++)
                AppDropdownItem(
                  value: m,
                  label: DateText.monthLong(DateTime(2000, m)),
                ),
            ],
            onChanged: (m) => setModalState(() => billingMonth = m),
          ),
        ],
        const SizedBox(height: 20),
        PrimaryButton(
          onPressed: () async {
            final name = nameController.text.trim();
            final amt = amountController.amount ?? 0.0;
            if (name.isEmpty || amt <= 0) return;

            final sub = Subscription(
              id: subToEdit?.id ?? '',
              name: name,
              amount: amt,
              cycle: selectedCycle,
              billingDay: billingDay,
              billingMonth: selectedCycle == BillingCycle.yearly
                  ? billingMonth
                  : null,
              categoryId:
                  subToEdit?.categoryId ??
                  (categories.isEmpty
                      ? 'cat_general'
                      : categories
                            .firstWhere(
                              (c) => !c.isIncome,
                              orElse: () => categories.first,
                            )
                            .id),
              accountId:
                  subToEdit?.accountId ??
                  (accounts.isNotEmpty ? accounts.first.id : 'acc_default'),
              isActive: subToEdit?.isActive ?? true,
            );

            if (subToEdit != null) {
              await commands.updateSubscription(sub);
            } else {
              await commands.addSubscription(sub);
            }
            if (ctx.mounted) Navigator.pop(ctx);
          },
          child: Text(
            subToEdit != null ? 'Update Subscription' : 'Add Subscription',
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commands = ref.commands;
    final subscriptions = ref.watch(subscriptionsProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscriptions & Bills'),
        actions: [
          IconButton(
            tooltip: 'Add Subscription',
            icon: const Icon(Icons.add),
            onPressed: () => _showAddEditSubscriptionDialog(context, ref),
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
                Column(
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
                    CurrencyText(
                      amount: subscriptions.monthlyCost,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: context.expenseColor,
                      ),
                    ),
                  ],
                ),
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
                        _showAddEditSubscriptionDialog(context, ref),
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
                      final daysLeft = sub.daysUntilRenewal;

                      return AppCard(
                        onTap: () =>
                            _showAddEditSubscriptionDialog(context, ref, sub),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor:
                                  (sub.isActive
                                          ? AppColors.primary
                                          : Colors.grey)
                                      .withAlpha(35),
                              child: Icon(
                                Icons.repeat,
                                color: sub.isActive
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.grey,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sub.name,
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
                                        : 'Due in $daysLeft days'} (${DateText.shortDate(sub.nextBillingDate)})',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: theme.textTheme.bodySmall?.color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                CurrencyText(
                                  amount: sub.amount,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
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
                                      tooltip: 'Log this payment as an expense',
                                      icon: Icons.check_circle_outline,
                                      onPressed: () {
                                        commands.logSubscriptionPayment(sub);
                                        showNotice(
                                          ScaffoldMessenger.of(context),
                                          'Logged ${sub.name} as an expense',
                                          kind: NoticeKind.success,
                                        );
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
                                        await commands.deleteSubscription(
                                          sub.id,
                                        );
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
        onPressed: () => _showAddEditSubscriptionDialog(context, ref),
      ),
    );
  }
}
