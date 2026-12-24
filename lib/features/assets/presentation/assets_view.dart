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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AssetFormSheet(assetToEdit: assetToEdit),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commands = ref.commands;
    final loans = ref.watch(loansProvider);
    final assets = ref.watch(assetsProvider);
    final totalBalance = ref.watch(totalBalanceProvider);
    final netWorth = ref.watch(netWorthProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assets & Net Worth'),
        actions: [
          IconButton(
            tooltip: 'Add Asset',
            icon: const Icon(Icons.add),
            onPressed: () => _showAddEditAssetDialog(context, ref),
          ),
        ],
      ),
      body: Column(
        children: [
          // Net Worth Summary Card
          Container(
            margin: const EdgeInsets.all(20),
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
                  'Total Net Worth',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                CurrencyText(
                  amount: netWorth,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _breakdownMetric(
                        theme,
                        'Bank & Cash',
                        totalBalance,
                        null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _breakdownMetric(
                        theme,
                        'Tracked Assets',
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
                        'Money Lent',
                        loans.outstanding(LoanType.lent),
                        context.incomeColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _breakdownMetric(
                        theme,
                        'Debts Owed',
                        loans.outstanding(LoanType.borrowed),
                        context.expenseColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: assets.isEmpty
                ? EmptyState(
                    icon: Icons.account_balance_outlined,
                    title: 'No Assets Logged',
                    subtitle: 'Track your investments, real estate, gold, and crypto portfolios alongside daily spending.',
                    buttonText: 'Add First Asset',
                    onButtonPressed: () =>
                        _showAddEditAssetDialog(context, ref),
                  )
                : ListView.separated(
                    padding: context.scrollPadding(
                      top: 0,
                      bottom: 0,
                      fab: true,
                    ),
                    itemCount: assets.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final asset = assets[index];
                      final col = Color(asset.colorValue);

                      return AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: col.withAlpha(35),
                              child: Icon(
                                AppIcons.resolve(asset.iconCode),
                                color: col,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    asset.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${asset.type.displayName} • Updated ${DateText.shortDate(asset.updatedAt)}',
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
                                  amount: asset.value,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    IconButton(
                                      tooltip: 'Edit asset',
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                      ),
                                      onPressed: () => _showAddEditAssetDialog(
                                        context,
                                        ref,
                                        asset,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete asset',
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 18,
                                      ),
                                      onPressed: () async {
                                        final messenger = ScaffoldMessenger.of(
                                          context,
                                        );
                                        final ok = await confirmDestructive(
                                          context,
                                          title: 'Delete asset?',
                                          message:
                                              '"${asset.name}" will be removed from your net worth.',
                                        );
                                        if (!ok) return;
                                        await commands.deleteAsset(asset.id);
                                        showUndoSnackBar(
                                          messenger,
                                          'Asset deleted',
                                          () => commands.addAsset(asset),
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
        tooltip: 'Add Asset',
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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            color: theme.textTheme.bodySmall?.color,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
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
    final name = _nameController.text.trim();
    final val = _valueController.amount ?? 0.0;
    final nameErr = name.isEmpty ? 'Please enter an asset name' : null;
    final valErr = val <= 0 ? 'Enter a value greater than 0' : null;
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
    if (_selectedType == AssetType.crypto) {
      iconCode = AppIcons.codeOf(Icons.currency_bitcoin);
      colorValue = 0xFFFB8C00;
    } else if (_selectedType == AssetType.realEstate) {
      iconCode = AppIcons.codeOf(Icons.apartment);
      colorValue = 0xFF8E24AA;
    } else if (_selectedType == AssetType.vehicle) {
      iconCode = AppIcons.codeOf(Icons.directions_car);
      colorValue = 0xFF1E88E5;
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

    if (edit != null) {
      await commands.updateAsset(asset);
    } else {
      await commands.addAsset(asset);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.assetToEdit;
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
              edit != null ? 'Edit Asset' : 'New Asset',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              decoration: InputDecoration(
                labelText: 'Asset Name',
                hintText: 'e.g. S&P 500 Index, Bitcoin, Apartment 4B',
                errorText: _nameError,
              ),
            ),
            const SizedBox(height: 12),
            MoneyField(
              controller: _valueController,
              label: 'Current value',
              errorText: _valueError,
              onChanged: (_) {
                if (_valueError != null) setState(() => _valueError = null);
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Asset Category',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AssetType.values.map((t) {
                final isSelected = _selectedType == t;
                return ChoiceChip(
                  showCheckmark: false,
                  label: Text(t.displayName),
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
              child: Text(edit != null ? 'Update Asset' : 'Add Asset'),
            ),
          ],
        ),
      ),
    );
  }
}
