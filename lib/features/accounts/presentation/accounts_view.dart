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
      showDragHandle: true,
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
    final isCupertino = theme.platform == TargetPlatform.iOS;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.accountsTitle),
        actions: [
          if (isCupertino)
            IconButton(
              tooltip: l10n.accountsAddTooltip,
              icon: const Icon(Icons.add),
              onPressed: () => _showAddEditAccountDialog(context, ref),
            ),
        ],
      ),
      body: LongPressReorderList<Account>(
        padding: context.scrollPadding(fab: !isCupertino),
        items: accounts,
        idOf: (acc) => acc.id,
        onReorder: commands.reorderAccounts,
        itemBuilder: (context, acc) {
          final color = Color(acc.colorValue);
          final displayName = localizedAccountName(acc, l10n);

          return AppCard(
            onTap: () => _showAddEditAccountDialog(context, ref, acc),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withAlpha(35),
                  child: Icon(
                    AppIcons.resolve(acc.iconCode),
                    color: AppColors.iconOnTint(
                      color,
                      isDark: theme.brightness == Brightness.dark,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        maxLines: 2,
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
                            maxLines: 2,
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
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: CurrencyText(
                        amount: acc.balance,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: acc.balance >= 0 ? null : context.expenseColor,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: theme.textTheme.bodySmall?.color,
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: isCupertino
          ? null
          : FloatingActionButton(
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

    final saved = edit != null
        ? await commands.updateAccount(acc)
        : await commands.addAccount(acc);
    if (saved && mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final edit = widget.accountToEdit;
    if (edit == null) return;
    final l10n = context.l10n;
    final commands = ref.commands;
    final accounts = ref.read(accountsProvider);
    final messenger = ScaffoldMessenger.of(context);
    final displayName = localizedAccountName(edit, l10n);
    final ok = await confirmDestructive(
      context,
      title: l10n.accountsDeleteTitle,
      message: l10n.accountsDeleteMessage(displayName),
      confirmLabel: l10n.actionDelete,
    );
    if (!ok) return;
    final position = accounts.indexWhere((a) => a.id == edit.id);
    final error = await commands.deleteAccount(edit.id);
    if (error != null) {
      showNotice(messenger, error, kind: NoticeKind.error);
      return;
    }
    if (mounted) Navigator.pop(context);
    showUndoSnackBar(
      messenger,
      l10n.accountsDeleted,
      () => commands.addAccount(edit, index: position),
      actionLabel: l10n.actionUndo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final edit = widget.accountToEdit;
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
            SwitchListTile.adaptive(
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
            if (edit != null) ...[
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(l10n.actionDelete),
                  style: TextButton.styleFrom(
                    foregroundColor: context.expenseColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
