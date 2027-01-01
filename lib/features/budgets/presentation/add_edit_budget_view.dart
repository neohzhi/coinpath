import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/widgets/field_label.dart';
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

class AddEditBudgetView extends ConsumerStatefulWidget {
  final Budget? budgetToEdit;

  const AddEditBudgetView({super.key, this.budgetToEdit});

  @override
  ConsumerState<AddEditBudgetView> createState() => _AddEditBudgetViewState();
}

class _AddEditBudgetViewState extends ConsumerState<AddEditBudgetView> {
  late TextEditingController _nameController;
  late MoneyEditingController _limitController;
  late MoneyEditingController _rolloverController;
  late BudgetPeriod _selectedPeriod;
  late bool _rolloverEnabled;
  late List<String> _selectedCategoryIds;
  int _removedOrphanCount = 0;

  @override
  void initState() {
    super.initState();
    final b = widget.budgetToEdit;
    _nameController = TextEditingController(text: b?.name ?? '');
    final decimals = ref.read(moneyProvider).decimals;
    _limitController = MoneyEditingController(
      amount: b?.limitAmount,
      decimals: decimals,
    );
    _rolloverController = MoneyEditingController(
      amount: b?.rolloverAmount,
      decimals: decimals,
      allowNegative: true,
    );
    _selectedPeriod = b?.period ?? BudgetPeriod.monthly;
    _rolloverEnabled = b?.rolloverEnabled ?? true;
    final validExpenseIds = ref
        .read(categoriesProvider)
        .where((c) => !c.isIncome)
        .map((c) => c.id)
        .toSet();
    if (b != null) {
      _selectedCategoryIds = b.categoryIds
          .where(validExpenseIds.contains)
          .toList();
      _removedOrphanCount = b.categoryIds.length - _selectedCategoryIds.length;
    } else {
      _selectedCategoryIds = [];
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _limitController.dispose();
    _rolloverController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    final limit = _limitController.amount ?? 0.0;
    final rollover = _rolloverController.amount ?? 0.0;

    if (name.isEmpty) {
      showNotice(
        ScaffoldMessenger.of(context),
        l10n.budgetsErrName,
        kind: NoticeKind.error,
      );
      return;
    }
    if (limit <= 0) {
      showNotice(
        ScaffoldMessenger.of(context),
        l10n.budgetsErrLimit,
        kind: NoticeKind.error,
      );
      return;
    }

    final commands = ref.commands;
    final isEditing = widget.budgetToEdit != null;

    final budget = Budget(
      id: isEditing ? widget.budgetToEdit!.id : '',
      name: name,
      limitAmount: limit,
      categoryIds: _selectedCategoryIds,
      period: _selectedPeriod,
      rolloverEnabled: _rolloverEnabled,
      rolloverAmount: rollover,
      createdAt: isEditing ? widget.budgetToEdit!.createdAt : DateTime.now(),
    );

    if (isEditing) {
      await commands.updateBudget(budget);
    } else {
      await commands.addBudget(budget);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final commands = ref.commands;
    final categories = ref.watch(categoriesProvider);
    final budgets = ref.watch(budgetsProvider);
    final theme = Theme.of(context);
    final isEditing = widget.budgetToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.budgetsEditTitle : l10n.budgetsNewTooltip),
        actions: [
          if (isEditing)
            IconButton(
              tooltip: l10n.budgetsDeleteTooltip,
              icon: Icon(Icons.delete_outline, color: context.expenseColor),
              onPressed: () async {
                final budget = widget.budgetToEdit!;
                final ok = await confirmDestructive(
                  context,
                  title: l10n.budgetsDeleteTitle,
                  message: l10n.budgetsDeleteMessage(budget.name),
                  confirmLabel: l10n.actionDelete,
                );
                if (!ok || !context.mounted) return;
                final messenger = ScaffoldMessenger.of(context);
                final position = budgets.indexWhere((b) => b.id == budget.id);
                await commands.deleteBudget(budget.id);
                showUndoSnackBar(
                  messenger,
                  l10n.budgetsDeleted,
                  () => commands.addBudget(budget, index: position),
                  actionLabel: l10n.actionUndo,
                );
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: context.scrollPadding(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel(l10n.budgetsNameLabel),
            const SizedBox(height: 8),
            Semantics(
              label: l10n.budgetsNameLabel,
              child: TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: l10n.budgetsNameHint,
                  prefixIcon: const Icon(Icons.label_outline),
                ),
              ),
            ),
            const SizedBox(height: 20),
            FieldLabel(l10n.budgetsLimitLabel),
            const SizedBox(height: 8),
            MoneyField(
              controller: _limitController,
              label: l10n.budgetsLimitLabel,
              showLabel: false,
            ),
            const SizedBox(height: 20),
            FieldLabel(l10n.budgetsPeriodLabel),
            const SizedBox(height: 8),
            SegmentedButton<BudgetPeriod>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
              segments: BudgetPeriod.values.map((p) {
                return ButtonSegment(
                  value: p,
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(p.localized(l10n), maxLines: 1),
                  ),
                );
              }).toList(),
              selected: {_selectedPeriod},
              onSelectionChanged: (set) =>
                  setState(() => _selectedPeriod = set.first),
            ),
            const SizedBox(height: 20),
            Material(
              color: theme.colorScheme.surfaceContainerHighest,
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.circular(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile.adaptive(
                    contentPadding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    title: Text(
                      l10n.budgetsRolloverTitle,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(l10n.budgetsRolloverSubtitle),
                    value: _rolloverEnabled,
                    onChanged: (val) => setState(() => _rolloverEnabled = val),
                  ),
                  if (_rolloverEnabled)
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        4,
                        16,
                        16,
                      ),
                      child: MoneyField(
                        controller: _rolloverController,
                        label: l10n.budgetsInitialRollover,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FieldLabel(l10n.budgetsIncludedCategories),
            const SizedBox(height: 4),
            Text(
              l10n.budgetsAllCategoriesHint,
              style: TextStyle(
                fontSize: 12,
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
            if (_removedOrphanCount > 0) ...[
              const SizedBox(height: 6),
              Text(
                l10n.budgetsOrphanCleared(_removedOrphanCount),
                style: TextStyle(fontSize: 12, color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.where((c) => !c.isIncome).map((cat) {
                final isSelected = _selectedCategoryIds.contains(cat.id);
                final catColor = Color(cat.colorValue);
                return FilterChip(
                  showCheckmark: false,
                  label: Text(localizedCategoryName(cat, l10n)),
                  selected: isSelected,
                  selectedColor: catColor.withAlpha(45),
                  side: BorderSide(
                    color: isSelected ? catColor : Colors.transparent,
                  ),
                  labelStyle: TextStyle(
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                  avatar: Icon(
                    AppIcons.resolve(cat.iconCode),
                    size: 16,
                    color: AppColors.iconOnTint(
                      catColor,
                      isDark: theme.brightness == Brightness.dark,
                      tintAlpha: isSelected ? 45 : 0,
                      surface: theme.colorScheme.surface,
                    ),
                  ),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedCategoryIds.add(cat.id);
                      } else {
                        _selectedCategoryIds.remove(cat.id);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              height: 56,
              onPressed: _save,
              child: Text(
                isEditing ? l10n.actionSaveChanges : l10n.budgetsCreate,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
