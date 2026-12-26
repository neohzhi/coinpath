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
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/core/widgets/compact_icon_button.dart';

class AccountsView extends ConsumerWidget {
  const AccountsView({super.key});

  void _showAddEditAccountDialog(
    BuildContext context,
    WidgetRef ref, [
    Account? accountToEdit,
  ]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AccountFormSheet(accountToEdit: accountToEdit),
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            acc.type.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.textTheme.bodySmall?.color,
                            ),
                          ),
                          if (acc.isExcludedFromTotal)
                            Text(
                              '• Excluded',
                              style: TextStyle(
                                fontSize: 11,
                                color: context.warningColor,
                              ),
                            ),
                        ],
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
                          alignment: Alignment.centerRight,
                          child: CurrencyText(
                            amount: acc.balance,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: acc.balance >= 0
                                  ? null
                                  : context.expenseColor,
                            ),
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
                                final error = await commands.deleteAccount(
                                  acc.id,
                                );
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
                                    () => commands.addAccount(
                                      acc,
                                      index: position,
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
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

class _AccountFormSheet extends ConsumerStatefulWidget {
  const _AccountFormSheet({this.accountToEdit});

  final Account? accountToEdit;

  @override
  ConsumerState<_AccountFormSheet> createState() => _AccountFormSheetState();
}

class _AccountFormSheetState extends ConsumerState<_AccountFormSheet> {
  late final TextEditingController _nameController;
  late final MoneyEditingController _balanceController;
  late AccountType _selectedType;
  late int _selectedColor;
  late bool _isExcluded;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    final edit = widget.accountToEdit;
    final decimals = ref.read(moneyProvider).decimals;
    _nameController = TextEditingController(text: edit?.name ?? '');
    // Negative balances are valid (credit cards, overdrafts): the field has a +/- button.
    _balanceController = MoneyEditingController(
      amount: edit?.balance,
      decimals: decimals,
      allowNegative: true,
    );
    _selectedType = edit?.type ?? AccountType.bank;
    _selectedColor = edit?.colorValue ?? 0xFF00897B;
    _isExcluded = edit?.isExcludedFromTotal ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Please enter an account name');
      return;
    }
    final edit = widget.accountToEdit;
    final commands = ref.commands;
    final bal = _balanceController.amount ?? 0.0;
    final iconCode = _selectedType.icon.codePoint;

    // An untouched field keeps the latest balance: it can change while
    // this sheet is open (for example, a home-screen widget tap).
    final latest = edit != null && bal == edit.balance
        ? ref.read(accountsProvider).byId(edit.id)?.balance
        : null;

    final acc = Account(
      id: edit?.id ?? '',
      name: name,
      type: _selectedType,
      balance: latest ?? Money.round2(bal),
      colorValue: _selectedColor,
      iconCode: iconCode,
      isExcludedFromTotal: _isExcluded,
    );

    if (edit != null) {
      await commands.updateAccount(acc);
    } else {
      await commands.addAccount(acc);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.accountToEdit;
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
              edit != null ? 'Edit Account' : 'New Account',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              decoration: InputDecoration(
                labelText: 'Account Name',
                hintText: 'e.g. Chase Checking, Cash Wallet',
                errorText: _nameError,
              ),
            ),
            const SizedBox(height: 12),
            MoneyField(
              controller: _balanceController,
              label: edit != null ? 'Current balance' : 'Initial balance',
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
                final isSelected = _selectedType == type;
                return ChoiceChip(
                  showCheckmark: false,
                  label: Text(type.displayName),
                  selected: isSelected,
                  onSelected: (val) {
                    if (val) setState(() => _selectedType = type);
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
              selected: _selectedColor,
              onChanged: (value) => setState(() => _selectedColor = value),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Exclude from Total Balance'),
              value: _isExcluded,
              onChanged: (val) => setState(() => _isExcluded = val),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              onPressed: _save,
              child: Text(edit != null ? 'Update Account' : 'Add Account'),
            ),
          ],
        ),
      ),
    );
  }
}
