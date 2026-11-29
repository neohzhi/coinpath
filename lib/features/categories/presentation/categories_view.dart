import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/app/state/app_controller.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/color_swatch_picker.dart';
import 'package:coinpath/core/widgets/long_press_reorder_grid.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/form_sheet.dart';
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
    AppController state,
    bool isIncomeTab, [
    Category? catToEdit,
  ]) {
    final nameController = TextEditingController(text: catToEdit?.name ?? '');
    int selectedIcon = catToEdit?.iconCode ?? AppIcons.pickable.first.codePoint;
    int selectedColor = catToEdit?.colorValue ?? 0xFF00897B;
    bool isIncome = catToEdit?.isIncome ?? isIncomeTab;

    showFormSheet(
      context,
      builder: (ctx, setModalState) => [
        Text(
          catToEdit != null ? 'Edit Category' : 'New Category',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Category Name',
            hintText: 'e.g. Groceries, Gym, Salary',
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
          children: _iconOptions.map((code) {
            final isSelected = selectedIcon == code;
            return Semantics(
              button: true,
              selected: isSelected,
              label:
                  'Icon ${_iconOptions.indexOf(code) + 1} of ${_iconOptions.length}',
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setModalState(() => selectedIcon = code),
                child: Container(
                  padding: const EdgeInsets.all(13), // 22 + 26 = 48dp
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    AppIcons.resolve(code),
                    color: isSelected
                        ? AppColors.onColor(
                            Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    size: 22,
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
          selected: selectedColor,
          onChanged: (value) => setModalState(() => selectedColor = value),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          onPressed: () async {
            final name = nameController.text.trim();
            if (name.isEmpty) return;

            // copyWith keeps isDefault etc.; rebuilding the object used to drop them.
            final cat = catToEdit != null
                ? catToEdit.copyWith(
                    name: name,
                    iconCode: selectedIcon,
                    colorValue: selectedColor,
                  )
                : Category(
                    id: '',
                    name: name,
                    iconCode: selectedIcon,
                    colorValue: selectedColor,
                    isIncome: isIncome,
                  );

            if (catToEdit != null) {
              await state.updateCategory(cat);
            } else {
              await state.addCategory(cat);
            }
            if (ctx.mounted) Navigator.pop(ctx);
          },
          child: Text(catToEdit != null ? 'Update Category' : 'Add Category'),
        ),
        if (catToEdit != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text(
                  'Delete category',
                  style: TextStyle(color: Colors.red),
                ),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final ok = await confirmDestructive(
                    context,
                    title: 'Delete category?',
                    message:
                        'Transactions, budgets and templates using "${catToEdit.name}" will be moved to "${catToEdit.isIncome ? 'Other Income' : 'Other'}".',
                  );
                  if (!ok) return;
                  final error = await state.deleteCategory(catToEdit.id);
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (error != null) {
                    showNotice(messenger, error, kind: NoticeKind.error);
                  }
                },
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watchApp();

    final expenseCategories = state.categories
        .where((c) => !c.isIncome)
        .toList();
    final incomeCategories = state.categories.where((c) => c.isIncome).toList();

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
          _buildCategoryGrid(
            context,
            state,
            expenseCategories,
            isIncome: false,
          ),
          _buildCategoryGrid(context, state, incomeCategories, isIncome: true),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Add Category',
        child: const Icon(Icons.add),
        onPressed: () => _showAddEditCategoryDialog(
          context,
          state,
          _tabController.index == 1,
        ),
      ),
    );
  }

  Widget _buildCategoryGrid(
    BuildContext context,
    AppController state,
    List<Category> list, {
    required bool isIncome,
  }) {
    return LongPressReorderGrid<Category>(
      padding: context.scrollPadding(top: 20, bottom: 20, fab: true),
      items: list,
      idOf: (cat) => cat.id,
      crossAxisCount: 2,
      spacing: 12,
      childAspectRatio: 2.2,
      onReorder: (oldIndex, newIndex) => state.reorderCategories(
        isIncome: isIncome,
        oldIndex: oldIndex,
        newIndex: newIndex,
      ),
      itemBuilder: (context, cat) {
        final col = Color(cat.colorValue);

        return AppCard(
          onTap: () =>
              _showAddEditCategoryDialog(context, state, isIncome, cat),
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
