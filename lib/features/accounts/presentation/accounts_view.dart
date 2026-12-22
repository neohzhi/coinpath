import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/accounts/presentation/account_type_icon.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/color_swatch_picker.dart';
import 'package:coinpath/core/widgets/long_press_reorder_list.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/form_sheet.dart';
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/core/widgets/compact_icon_button.dart';

class AccountsView extends ConsumerWidget {
  const AccountsView({super.key});

  void _showAddEditAccountDialog(
    BuildContext context,
    WidgetRef ref, [
    Account? accountToEdit,
  ]) {
    final commands = ref.commands;
    final money = ref.read(moneyProvider);
    final nameController = TextEditingController(
      text: accountToEdit?.name ?? '',
    );
    // Negative balances are valid (credit cards, overdrafts): the field has a +/- button.
    final balanceController = MoneyEditingController(
      amount: accountToEdit?.balance,
      decimals: money.decimals,
      allowNegative: true,
    );
    AccountType selectedType = accountToEdit?.type ?? AccountType.bank;
    int selectedColor = accountToEdit?.colorValue ?? 0xFF00897B;
    bool isExcluded = accountToEdit?.isExcludedFromTotal ?? false;

    showFormSheet(
      context,
      builder: (ctx, setModalState) => [
        Text(
          accountToEdit != null ? 'Edit Account' : 'New Account',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Account Name',
            hintText: 'e.g. Chase Checking, Cash Wallet',
          ),
        ),
        const SizedBox(height: 12),
        MoneyField(
          controller: balanceController,
          label: accountToEdit != null ? 'Current balance' : 'Initial balance',
        ),
        const SizedBox(height: 16),
        const Text(
          'Account Type',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AccountType.values.map((type) {
            final isSelected = selectedType == type;
            return ChoiceChip(
              showCheckmark: false,
              label: Text(type.displayName),
              selected: isSelected,
              onSelected: (val) {
                if (val) setModalState(() => selectedType = type);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        const Text(
          'Color Accent',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        ColorSwatchPicker(
          selected: selectedColor,
          onChanged: (value) => setModalState(() => selectedColor = value),
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Exclude from Total Balance'),
          value: isExcluded,
          onChanged: (val) => setModalState(() => isExcluded = val),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          onPressed: () async {
            final name = nameController.text.trim();
            if (name.isEmpty) return;
            final bal = balanceController.amount ?? 0.0;
            final iconCode = selectedType.icon.codePoint;

            // An untouched field keeps the latest balance: it can change while
            // this sheet is open (for example, a home-screen widget tap).
            final latest = accountToEdit != null && bal == accountToEdit.balance
                ? ref.read(accountsProvider).byId(accountToEdit.id)?.balance
                : null;

            final acc = Account(
              id: accountToEdit?.id ?? '',
              name: name,
              type: selectedType,
              balance: latest ?? Money.round2(bal),
              colorValue: selectedColor,
              iconCode: iconCode,
              isExcludedFromTotal: isExcluded,
            );

            if (accountToEdit != null) {
              await commands.updateAccount(acc);
            } else {
              await commands.addAccount(acc);
            }
            if (ctx.mounted) Navigator.pop(ctx);
          },
          child: Text(accountToEdit != null ? 'Update Account' : 'Add Account'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commands = ref.commands;
    final accounts = ref.watch(accountsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accounts'),
        actions: [
          IconButton(
            tooltip: 'Add Account',
            icon: const Icon(Icons.add),
            onPressed: () => _showAddEditAccountDialog(context, ref),
          ),
        ],
      ),
      body: LongPressReorderList<Account>(
        padding: context.scrollPadding(fab: true),
        items: accounts,
        idOf: (acc) => acc.id,
        onReorder: commands.reorderAccounts,
        itemBuilder: (context, acc) {
          final color = Color(acc.colorValue);

          return AppCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withAlpha(35),
                  child: Icon(AppIcons.resolve(acc.iconCode), color: color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        acc.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            acc.type.displayName,
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.textTheme.bodySmall?.color,
                            ),
                          ),
                          if (acc.isExcludedFromTotal) ...[
                            const SizedBox(width: 6),
                            const Text(
                              '• Excluded',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    CurrencyText(
                      amount: acc.balance,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: acc.balance >= 0 ? null : context.expenseColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CompactIconButton(
                          tooltip: 'Edit',
                          icon: Icons.edit_outlined,
                          onPressed: () =>
                              _showAddEditAccountDialog(context, ref, acc),
                        ),
                        CompactIconButton(
                          tooltip: 'Delete',
                          icon: Icons.delete_outline,
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final ok = await confirmDestructive(
                              context,
                              title: 'Delete account?',
                              message:
                                  '"${acc.name}" will be removed. Accounts that still have transactions cannot be deleted.',
                            );
                            if (!ok) return;
                            final position = accounts.indexWhere(
                              (a) => a.id == acc.id,
                            );
                            final error = await commands.deleteAccount(acc.id);
                            if (error != null) {
                              showNotice(
                                messenger,
                                error,
                                kind: NoticeKind.error,
                              );
                            } else {
                              showUndoSnackBar(
                                messenger,
                                'Account deleted',
                                () => commands.addAccount(acc, index: position),
                              );
                            }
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
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Add Account',
        child: const Icon(Icons.add),
        onPressed: () => _showAddEditAccountDialog(context, ref),
      ),
    );
  }
}
