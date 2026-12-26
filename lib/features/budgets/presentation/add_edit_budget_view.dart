import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/core/widgets/field_label.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/primary_button.dart';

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
    // The opening rollover may be negative (an overspend carried in).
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
    final name = _nameController.text.trim();
    final limit = _limitController.amount ?? 0.0;
    final rollover = _rolloverController.amount ?? 0.0;

    if (name.isEmpty) {
      showNotice(
        ScaffoldMessenger.of(context),
        'Please enter a budget name',
        kind: NoticeKind.error,
      );
      return;
    }
    if (limit <= 0) {
      showNotice(
        ScaffoldMessenger.of(context),
        'Please enter a budget limit greater than 0',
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
    final commands = ref.commands;
    final categories = ref.watch(categoriesProvider);
    final budgets = ref.watch(budgetsProvider);
    final theme = Theme.of(context);
    final isEditing = widget.budgetToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Budget' : 'New Budget'),
        actions: [
          if (isEditing)
            IconButton(
              tooltip: 'Delete budget',
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () async {
                final budget = widget.budgetToEdit!;
                final ok = await confirmDestructive(
                  context,
                  title: 'Delete budget?',
                  message:
                      '"${budget.name}" will be removed. Your transactions are not affected.',
                );
                if (!ok || !context.mounted) return;
                final messenger = ScaffoldMessenger.of(context);
                final position = budgets.indexWhere((b) => b.id == budget.id);
                await commands.deleteBudget(budget.id);
                showUndoSnackBar(
                  messenger,
                  'Budget deleted',
                  () => commands.addBudget(budget, index: position),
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
            const FieldLabel('Budget Name'),
            const SizedBox(height: 8),
            Semantics(
              label: 'Budget name',
              child: TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'e.g. Dining Out, Entertainment, Groceries',
                  prefixIcon: Icon(Icons.label_outline),
                ),
              ),
            ),
            const SizedBox(height: 20),

            const FieldLabel('Spending Limit'),
            const SizedBox(height: 8),
            // The heading above is the visible title; the label is kept for screen readers only.
            MoneyField(
              controller: _limitController,
              label: 'Spending limit',
              showLabel: false,
            ),
            const SizedBox(height: 20),

            const FieldLabel('Budget Cycle Period'),
            const SizedBox(height: 8),
            SegmentedButton<BudgetPeriod>(
              showSelectedIcon: false, // no checkmark: the selected segment is shown by its fill
              style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
              segments: BudgetPeriod.values.map((p) {
                return ButtonSegment(
                  value: p,
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(p.displayName, maxLines: 1),
                  ),
                );
              }).toList(),
              selected: {_selectedPeriod},
              onSelectionChanged: (set) =>
                  setState(() => _selectedPeriod = set.first),
            ),
            const SizedBox(height: 20),

            // Rollover Settings.
            // A Material (not a decorated Container) so the switch tile's ink
            // splash paints on this card instead of being hidden behind it.
            Material(
              color: theme.colorScheme.surfaceContainerHighest,
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.circular(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    title: const Text(
                      'Enable Rollover',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'Carries unused money forward or deducts overspent amounts',
                    ),
                    value: _rolloverEnabled,
                    onChanged: (val) => setState(() => _rolloverEnabled = val),
                  ),
                  if (_rolloverEnabled)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      child: MoneyField(
                        controller: _rolloverController,
                        label: 'Initial rollover balance (+ or -)',
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const FieldLabel('Included Categories'),
            const SizedBox(height: 4),
            Text(
              'Leave unselected to include all expense categories',
              style: TextStyle(
                fontSize: 12,
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
            if (_removedOrphanCount > 0) ...[
              const SizedBox(height: 6),
              Text(
                '$_removedOrphanCount missing or invalid category filter(s) were cleared and will be updated when you save.',
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.error,
                ),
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
                  label: Text(cat.name),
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
                    color: catColor,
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
                isEditing ? 'Save Changes' : 'Create Budget',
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
