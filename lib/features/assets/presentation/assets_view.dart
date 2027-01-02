import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/features/loans/domain/loan.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/assets/domain/asset_item.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/widgets/empty_state.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

class AssetsView extends ConsumerWidget {
  const AssetsView({super.key});

  void _showAddEditAssetDialog(
    BuildContext context,
    WidgetRef ref, [
    AssetItem? assetToEdit,
  ]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AssetFormSheet(assetToEdit: assetToEdit),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tag = context.activeLanguageTag;
    final loans = ref.watch(loansProvider);
    final assets = ref.watch(assetsProvider);
    final accounts = ref.watch(accountsProvider);
    final excludedCount = accounts.where((a) => a.isExcludedFromTotal).length;
    final totalBalance = ref.watch(totalBalanceProvider);
    final netWorth = ref.watch(netWorthProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isCupertino = theme.platform == TargetPlatform.iOS;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.assetsTitle),
        actions: [
          if (isCupertino)
            IconButton(
              tooltip: l10n.assetsAddTooltip,
              icon: const Icon(Icons.add),
              onPressed: () => _showAddEditAssetDialog(context, ref),
            ),
        ],
      ),
      body: ListView.separated(
        padding: context.scrollPadding(top: 16, bottom: 16, fab: !isCupertino),
        itemCount: assets.isEmpty ? 2 : assets.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF1B3830), const Color(0xFF13221E)]
                      : [const Color(0xFFE0F2F1), const Color(0xFFFFFFFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primary.withAlpha(80),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.assetsTotalNetWorth,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: CurrencyText(
                      amount: netWorth,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _breakdownMetric(
                          theme,
                          excludedCount > 0
                              ? '${l10n.assetsBankAndCash} (${l10n.carouselExcludedSuffix(excludedCount)})'
                              : l10n.assetsBankAndCash,
                          totalBalance,
                          null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _breakdownMetric(
                          theme,
                          l10n.assetsTrackedAssets,
                          assets.totalValue,
                          theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _breakdownMetric(
                          theme,
                          l10n.assetsMoneyLent,
                          loans.outstanding(LoanType.lent),
                          context.incomeColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _breakdownMetric(
                          theme,
                          l10n.assetsDebtsOwed,
                          loans.outstanding(LoanType.borrowed),
                          context.expenseColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }

          if (assets.isEmpty) {
            return EmptyState(
              icon: Icons.account_balance_outlined,
              title: l10n.assetsEmptyTitle,
              subtitle: l10n.assetsEmptySubtitle,
              buttonText: l10n.assetsAddFirst,
              onButtonPressed: () => _showAddEditAssetDialog(context, ref),
            );
          }

          final asset = assets[index - 1];
          final col = Color(asset.colorValue);

          return AppCard(
            onTap: () => _showAddEditAssetDialog(context, ref, asset),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: col.withAlpha(35),
                  child: Icon(
                    AppIcons.resolve(asset.iconCode),
                    color: AppColors.iconOnTint(
                      col,
                      isDark: Theme.of(context).brightness == Brightness.dark,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        asset.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.assetsUpdatedMeta(
                          asset.type.localized(l10n),
                          DateText.shortDate(asset.updatedAt, locale: tag),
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
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: CurrencyText(
                        amount: asset.value,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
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
              tooltip: l10n.assetsAddTooltip,
              child: const Icon(Icons.add),
              onPressed: () => _showAddEditAssetDialog(context, ref),
            ),
    );
  }

  Widget _breakdownMetric(
    ThemeData theme,
    String label,
    double amount,
    Color? color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            color: theme.textTheme.bodySmall?.color,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: CurrencyText(
            amount: amount,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _AssetFormSheet extends ConsumerStatefulWidget {
  const _AssetFormSheet({this.assetToEdit});

  final AssetItem? assetToEdit;

  @override
  ConsumerState<_AssetFormSheet> createState() => _AssetFormSheetState();
}

class _AssetFormSheetState extends ConsumerState<_AssetFormSheet> {
  late final TextEditingController _nameController;
  late final MoneyEditingController _valueController;
  late AssetType _selectedType;
  String? _nameError;
  String? _valueError;

  @override
  void initState() {
    super.initState();
    final edit = widget.assetToEdit;
    final decimals = ref.read(moneyProvider).decimals;
    _nameController = TextEditingController(text: edit?.name ?? '');
    _valueController = MoneyEditingController(
      amount: edit?.value,
      decimals: decimals,
    );
    _selectedType = edit?.type ?? AssetType.stocks;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    final val = _valueController.amount ?? 0.0;
    final nameErr = name.isEmpty ? l10n.assetsErrName : null;
    final valErr = val <= 0 ? l10n.assetsErrValue : null;
    if (nameErr != null || valErr != null) {
      setState(() {
        _nameError = nameErr;
        _valueError = valErr;
      });
      return;
    }

    final edit = widget.assetToEdit;
    final commands = ref.commands;
    int iconCode = AppIcons.codeOf(Icons.trending_up);
    int colorValue = 0xFF00897B;
    switch (_selectedType) {
      case AssetType.stocks:
        iconCode = AppIcons.codeOf(Icons.trending_up);
        colorValue = 0xFF00897B;
      case AssetType.crypto:
        iconCode = AppIcons.codeOf(Icons.currency_bitcoin);
        colorValue = 0xFFFB8C00;
      case AssetType.realEstate:
        iconCode = AppIcons.codeOf(Icons.apartment);
        colorValue = 0xFF8E24AA;
      case AssetType.vehicle:
        iconCode = AppIcons.codeOf(Icons.directions_car);
        colorValue = 0xFF1E88E5;
      case AssetType.cashEquivalent:
        iconCode = AppIcons.codeOf(Icons.savings_outlined);
        colorValue = 0xFF1565C0;
      case AssetType.gold:
        iconCode = AppIcons.codeOf(Icons.workspace_premium_outlined);
        colorValue = 0xFFFFB300;
      case AssetType.other:
        iconCode = AppIcons.codeOf(Icons.category_outlined);
        colorValue = 0xFF546E7A;
    }

    final asset = AssetItem(
      id: edit?.id ?? '',
      name: name,
      value: val,
      type: _selectedType,
      iconCode: (edit != null && edit.type == _selectedType)
          ? edit.iconCode
          : iconCode,
      colorValue: (edit != null && edit.type == _selectedType)
          ? edit.colorValue
          : colorValue,
      updatedAt: DateTime.now(),
    );

    final saved = edit != null
        ? await commands.updateAsset(asset)
        : await commands.addAsset(asset);
    if (saved && mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final edit = widget.assetToEdit;
    if (edit == null) return;
    final l10n = context.l10n;
    final commands = ref.commands;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirmDestructive(
      context,
      title: l10n.assetsDeleteTitle,
      message: l10n.assetsDeleteMessage(edit.name),
      confirmLabel: l10n.actionDelete,
    );
    if (!ok) return;
    final saved = await commands.deleteAsset(edit.id);
    if (!saved) return;
    if (mounted) Navigator.pop(context);
    showUndoSnackBar(
      messenger,
      l10n.assetsDeleted,
      () => commands.addAsset(edit),
      actionLabel: l10n.actionUndo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final edit = widget.assetToEdit;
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
              edit != null ? l10n.assetsEditTitle : l10n.assetsNewTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              decoration: InputDecoration(
                labelText: l10n.assetsNameLabel,
                hintText: l10n.assetsNameHint,
                errorText: _nameError,
              ),
            ),
            const SizedBox(height: 12),
            MoneyField(
              controller: _valueController,
              label: l10n.assetsCurrentValue,
              errorText: _valueError,
              onChanged: (_) {
                if (_valueError != null) setState(() => _valueError = null);
              },
            ),
            const SizedBox(height: 16),
            Text(
              l10n.assetsCategoryLabel,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AssetType.values.map((t) {
                final isSelected = _selectedType == t;
                return ChoiceChip(
                  showCheckmark: false,
                  label: Text(t.localized(l10n)),
                  selected: isSelected,
                  onSelected: (val) {
                    if (val) setState(() => _selectedType = t);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              onPressed: _save,
              child: Text(
                edit != null ? l10n.assetsUpdateButton : l10n.assetsAddTooltip,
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
