import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/color_swatch_picker.dart';
import 'package:coinpath/core/widgets/compact_icon_button.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/widgets/long_press_reorder_list.dart';
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/accounts/presentation/account_type_icon.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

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
    final l10n = context.l10n;
    final commands = ref.commands;
    final accounts = ref.watch(accountsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.accountsTitle),
        actions: [
          IconButton(
            tooltip: l10n.accountsAddTooltip,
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
          final displayName = localizedAccountName(acc, l10n);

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
                        displayName,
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
                            acc.type.localized(l10n),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.textTheme.bodySmall?.color,
                            ),
                          ),
                          if (acc.isExcludedFromTotal)
                            Text(
                              l10n.accountsExcludedBadge,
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
                          alignment: AlignmentDirectional.centerEnd,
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
                              tooltip: l10n.actionEdit,
                              icon: Icons.edit_outlined,
                              onPressed: () =>
                                  _showAddEditAccountDialog(context, ref, acc),
                            ),
                            CompactIconButton(
                              tooltip: l10n.actionDelete,
                              icon: Icons.delete_outline,
                              onPressed: () async {
                                final messenger = ScaffoldMessenger.of(context);
                                final ok = await confirmDestructive(
                                  context,
                                  title: l10n.accountsDeleteTitle,
                                  message: l10n.accountsDeleteMessage(
                                    displayName,
                                  ),
                                  confirmLabel: l10n.actionDelete,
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
                                    l10n.accountsDeleted,
                                    () => commands.addAccount(
                                      acc,
                                      index: position,
                                    ),
                                    actionLabel: l10n.actionUndo,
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
        tooltip: l10n.accountsAddTooltip,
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
  TextEditingController? _nameController;
  String? _initialShownName;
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_nameController == null) {
      final edit = widget.accountToEdit;
      final shown = edit == null
          ? ''
          : localizedAccountName(edit, context.l10n);
      _initialShownName = shown;
      _nameController = TextEditingController(text: shown);
    }
  }

  @override
  void dispose() {
    _nameController?.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final typed = _nameController!.text.trim();
    if (typed.isEmpty) {
      setState(() => _nameError = l10n.accountsErrName);
      return;
    }
    final edit = widget.accountToEdit;
    // Preserve canonical unlocalized name when user did not rename default starter account.
    final persistedName =
        (edit != null &&
            edit.id == 'acc_cash' &&
            edit.name == 'Cash' &&
            typed == _initialShownName)
        ? edit.name
        : typed;

    final commands = ref.commands;
    final bal = _balanceController.amount ?? 0.0;
    final iconCode = _selectedType.icon.codePoint;

    final latest = edit != null && bal == edit.balance
        ? ref.read(accountsProvider).byId(edit.id)?.balance
        : null;

    final acc = Account(
      id: edit?.id ?? '',
      name: persistedName,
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
    final l10n = context.l10n;
    final edit = widget.accountToEdit;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: 20,
        end: 20,
        top: 24,
        bottom: context.sheetBottomPadding(),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              edit != null ? l10n.accountsEditTitle : l10n.accountsNewTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              decoration: InputDecoration(
                labelText: l10n.accountsNameLabel,
                hintText: l10n.accountsNameHint,
                errorText: _nameError,
              ),
            ),
            const SizedBox(height: 12),
            MoneyField(
              controller: _balanceController,
              label: edit != null
                  ? l10n.accountsCurrentBalance
                  : l10n.accountsInitialBalance,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.accountsTypeLabel,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AccountType.values.map((type) {
                final isSelected = _selectedType == type;
                return ChoiceChip(
                  showCheckmark: false,
                  label: Text(type.localized(l10n)),
                  selected: isSelected,
                  onSelected: (val) {
                    if (val) setState(() => _selectedType = type);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.accountsColorAccent,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            ColorSwatchPicker(
              selected: _selectedColor,
              onChanged: (value) => setState(() => _selectedColor = value),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.accountsExcludeSwitch),
              value: _isExcluded,
              onChanged: (val) => setState(() => _isExcluded = val),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              onPressed: _save,
              child: Text(
                edit != null
                    ? l10n.accountsUpdateButton
                    : l10n.accountsAddTooltip,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
