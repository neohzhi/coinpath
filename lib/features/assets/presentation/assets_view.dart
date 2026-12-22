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
import 'package:coinpath/core/widgets/form_sheet.dart';
import 'package:coinpath/core/widgets/primary_button.dart';

class AssetsView extends ConsumerWidget {
  const AssetsView({super.key});

  void _showAddEditAssetDialog(
    BuildContext context,
    WidgetRef ref, [
    AssetItem? assetToEdit,
  ]) {
    final commands = ref.commands;
    final money = ref.read(moneyProvider);
    final nameController = TextEditingController(text: assetToEdit?.name ?? '');
    final valueController = MoneyEditingController(
      amount: assetToEdit?.value,
      decimals: money.decimals,
    );
    AssetType selectedType = assetToEdit?.type ?? AssetType.stocks;

    showFormSheet(
      context,
      builder: (ctx, setModalState) => [
        Text(
          assetToEdit != null ? 'Edit Asset' : 'New Asset',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Asset Name',
            hintText: 'e.g. S&P 500 Index, Bitcoin, Apartment 4B',
          ),
        ),
        const SizedBox(height: 12),
        MoneyField(controller: valueController, label: 'Current value'),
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
            final isSelected = selectedType == t;
            return ChoiceChip(
              showCheckmark: false,
              label: Text(t.displayName),
              selected: isSelected,
              onSelected: (val) {
                if (val) setModalState(() => selectedType = t);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          onPressed: () async {
            final name = nameController.text.trim();
            final val = valueController.amount ?? 0.0;
            if (name.isEmpty || val <= 0) return;

            int iconCode = 0xe66e; // trending_up
            int colorValue = 0xFF00897B;
            if (selectedType == AssetType.crypto) {
              iconCode = 0xe19f;
              colorValue = 0xFFFB8C00;
            } else if (selectedType == AssetType.realEstate) {
              iconCode = 0xe5d0;
              colorValue = 0xFF8E24AA;
            } else if (selectedType == AssetType.vehicle) {
              iconCode = 0xe1d7;
              colorValue = 0xFF1E88E5;
            }

            final asset = AssetItem(
              id: assetToEdit?.id ?? '',
              name: name,
              value: val,
              type: selectedType,
              iconCode: iconCode,
              colorValue: colorValue,
              updatedAt: DateTime.now(),
            );

            if (assetToEdit != null) {
              await commands.updateAsset(asset);
            } else {
              await commands.addAsset(asset);
            }
            Navigator.pop(ctx);
          },
          child: Text(assetToEdit != null ? 'Update Asset' : 'Add Asset'),
        ),
      ],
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bank & Cash',
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                        CurrencyText(
                          amount: totalBalance,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tracked Assets',
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                        CurrencyText(
                          amount: assets.totalValue,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Debts Owed',
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                        CurrencyText(
                          amount: loans.outstanding(LoanType.borrowed),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: context.expenseColor,
                          ),
                        ),
                      ],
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
}
