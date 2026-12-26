import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/data/seed_data.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/color_swatch_picker.dart';
import 'package:coinpath/core/widgets/long_press_reorder_grid.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/primary_button.dart';

class CategoriesView extends ConsumerStatefulWidget {
  const CategoriesView({super.key});

  @override
  ConsumerState<CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends ConsumerState<CategoriesView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static final List<int> _iconOptions = AppIcons.pickable
      .map(AppIcons.codeOf)
      .toList();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddEditCategoryDialog(
    BuildContext context,
    WidgetRef ref,
    bool isIncomeTab, [
    Category? catToEdit,
  ]) {
    final messenger = ScaffoldMessenger.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CategoryFormSheet(
        isIncomeTab: isIncomeTab,
        catToEdit: catToEdit,
        iconOptions: _iconOptions,
        messenger: messenger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);

    final expenseCategories = categories.where((c) => !c.isIncome).toList();
    final incomeCategories = categories.where((c) => c.isIncome).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Expense'),
            Tab(text: 'Income'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCategoryGrid(context, ref, expenseCategories, isIncome: false),
          _buildCategoryGrid(context, ref, incomeCategories, isIncome: true),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Add Category',
        child: const Icon(Icons.add),
        onPressed: () =>
            _showAddEditCategoryDialog(context, ref, _tabController.index == 1),
      ),
    );
  }

  Widget _buildCategoryGrid(
    BuildContext context,
    WidgetRef ref,
    List<Category> list, {
    required bool isIncome,
  }) {
    final commands = ref.commands;
    final screenW = MediaQuery.sizeOf(context).width;
    final tileW = ((screenW - 40 - 12) / 2).clamp(100.0, 600.0);
    final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
    final minH = (72.0 * scale).clamp(72.0, 140.0);
    final aspectRatio = (tileW / minH).clamp(1.2, 2.2);

    return LongPressReorderGrid<Category>(
      padding: context.scrollPadding(top: 20, bottom: 20, fab: true),
      items: list,
      idOf: (cat) => cat.id,
      crossAxisCount: 2,
      spacing: 12,
      childAspectRatio: aspectRatio,
      onReorder: (oldIndex, newIndex) => commands.reorderCategories(
        isIncome: isIncome,
        oldIndex: oldIndex,
        newIndex: newIndex,
      ),
      itemBuilder: (context, cat) {
        final col = Color(cat.colorValue);

        return AppCard(
          onTap: () => _showAddEditCategoryDialog(context, ref, isIncome, cat),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          radius: 16,
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: col.withAlpha(35),
                child: Icon(
                  AppIcons.resolve(cat.iconCode),
                  color: col,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  cat.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryFormSheet extends ConsumerStatefulWidget {
  const _CategoryFormSheet({
    required this.isIncomeTab,
    required this.catToEdit,
    required this.iconOptions,
    required this.messenger,
  });

  final bool isIncomeTab;
  final Category? catToEdit;
  final List<int> iconOptions;
  final ScaffoldMessengerState messenger;

  @override
  ConsumerState<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends ConsumerState<_CategoryFormSheet> {
  late final TextEditingController _nameController;
  late int _selectedIcon;
  late int _selectedColor;
  late bool _isIncome;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    final edit = widget.catToEdit;
    _nameController = TextEditingController(text: edit?.name ?? '');
    _selectedIcon = edit?.iconCode ?? AppIcons.pickable.first.codePoint;
    _selectedColor = edit?.colorValue ?? 0xFF00897B;
    _isIncome = edit?.isIncome ?? widget.isIncomeTab;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Please enter a category name');
      return;
    }
    final edit = widget.catToEdit;
    final existing = ref.read(categoriesProvider);
    final duplicate = existing.any(
      (c) =>
          c.isIncome == _isIncome &&
          c.id != edit?.id &&
          c.name.trim().toLowerCase() == name.toLowerCase(),
    );
    if (duplicate) {
      setState(() => _nameError = 'A category with this name already exists');
      return;
    }
    final commands = ref.commands;
    final cat = edit != null
        ? edit.copyWith(
            name: name,
            iconCode: _selectedIcon,
            colorValue: _selectedColor,
          )
        : Category(
            id: '',
            name: name,
            iconCode: _selectedIcon,
            colorValue: _selectedColor,
            isIncome: _isIncome,
          );

    if (edit != null) {
      await commands.updateCategory(cat);
    } else {
      await commands.addCategory(cat);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.catToEdit;
    final theme = Theme.of(context);
    final commands = ref.commands;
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
              edit != null ? 'Edit Category' : 'New Category',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              decoration: InputDecoration(
                labelText: 'Category Name',
                hintText: 'e.g. Groceries, Gym, Salary',
                errorText: _nameError,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Select Icon',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: widget.iconOptions.asMap().entries.map((entry) {
                final idx = entry.key;
                final code = entry.value;
                final isSelected = _selectedIcon == code;
                void selectIcon() => setState(() => _selectedIcon = code);
                return Semantics(
                  button: true,
                  selected: isSelected,
                  label: 'Icon ${idx + 1} of ${widget.iconOptions.length}',
                  excludeSemantics: true,
                  onTap: selectIcon,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: selectIcon,
                      child: Container(
                        padding: const EdgeInsets.all(13), // 22 + 26 = 48dp
                        decoration: BoxDecoration(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          AppIcons.resolve(code),
                          color: isSelected
                              ? AppColors.onColor(theme.colorScheme.primary)
                              : null,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              'Color Palette',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            ColorSwatchPicker(
              selected: _selectedColor,
              onChanged: (value) => setState(() => _selectedColor = value),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              onPressed: _save,
              child: Text(edit != null ? 'Update Category' : 'Add Category'),
            ),
            if (edit != null &&
                edit.id != SeedData.otherExpenseId &&
                edit.id != SeedData.otherIncomeId)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    icon: Icon(
                      Icons.delete_outline,
                      color: context.expenseColor,
                    ),
                    label: Text(
                      'Delete category',
                      style: TextStyle(color: context.expenseColor),
                    ),
                    onPressed: () async {
                      final categories = ref.read(categoriesProvider);
                      final targetId = edit.isIncome
                          ? SeedData.otherIncomeId
                          : SeedData.otherExpenseId;
                      final targetName =
                          categories.byId(targetId)?.name ??
                          (edit.isIncome ? 'Other Income' : 'Other');
                      final ok = await confirmDestructive(
                        context,
                        title: 'Delete category?',
                        message:
                            'Transactions, budgets, subscriptions and templates using "${edit.name}" will be moved to "$targetName".',
                      );
                      if (!ok) return;
                      final error = await commands.deleteCategory(edit.id);
                      if (context.mounted) Navigator.pop(context);
                      if (error != null) {
                        showNotice(
                          widget.messenger,
                          error,
                          kind: NoticeKind.error,
                        );
                      }
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
