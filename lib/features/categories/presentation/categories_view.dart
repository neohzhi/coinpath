import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/color_swatch_picker.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/widgets/long_press_reorder_grid.dart';
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/data/seed_data.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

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
      showDragHandle: true,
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
    final l10n = context.l10n;
    final categories = ref.watch(categoriesProvider);
    final isCupertino = Theme.of(context).platform == TargetPlatform.iOS;

    final expenseCategories = categories.where((c) => !c.isIncome).toList();
    final incomeCategories = categories.where((c) => c.isIncome).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categoriesTitle),
        actions: [
          if (isCupertino)
            IconButton(
              tooltip: l10n.categoriesAddTooltip,
              icon: const Icon(Icons.add),
              onPressed: () => _showAddEditCategoryDialog(
                context,
                ref,
                _tabController.index == 1,
              ),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.txTypeExpense),
            Tab(text: l10n.txTypeIncome),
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
      floatingActionButton: isCupertino
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: l10n.categoriesAddTooltip,
              child: const Icon(Icons.add),
              onPressed: () => _showAddEditCategoryDialog(
                context,
                ref,
                _tabController.index == 1,
              ),
            ),
    );
  }

  Widget _buildCategoryGrid(
    BuildContext context,
    WidgetRef ref,
    List<Category> list, {
    required bool isIncome,
  }) {
    final l10n = context.l10n;
    final commands = ref.commands;
    final isCupertino = Theme.of(context).platform == TargetPlatform.iOS;
    final screenW = MediaQuery.sizeOf(context).width;
    final tileW = ((screenW - 40 - 12) / 2).clamp(100.0, 600.0);
    final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
    final minH = (84.0 * scale).clamp(84.0, 180.0);
    final aspectRatio = (tileW / minH).clamp(scale > 1.3 ? 0.85 : 1.0, 2.0);

    return LongPressReorderGrid<Category>(
      padding: context.scrollPadding(top: 20, bottom: 20, fab: !isCupertino),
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
                  color: AppColors.iconOnTint(
                    col,
                    isDark: Theme.of(context).brightness == Brightness.dark,
                  ),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  localizedCategoryName(cat, l10n),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  maxLines: 3,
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
  TextEditingController? _nameController;
  String? _initialShownName;
  late int _selectedIcon;
  late int _selectedColor;
  late bool _isIncome;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    final edit = widget.catToEdit;
    _selectedIcon = edit?.iconCode ?? AppIcons.pickable.first.codePoint;
    _selectedColor = edit?.colorValue ?? 0xFF00897B;
    _isIncome = edit?.isIncome ?? widget.isIncomeTab;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_nameController == null) {
      final edit = widget.catToEdit;
      final shown = edit == null
          ? ''
          : localizedCategoryName(edit, context.l10n);
      _initialShownName = shown;
      _nameController = TextEditingController(text: shown);
    }
  }

  @override
  void dispose() {
    _nameController?.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final typed = _nameController!.text.trim();
    if (typed.isEmpty) {
      setState(() => _nameError = l10n.categoriesErrName);
      return;
    }
    final edit = widget.catToEdit;
    // Never write a translated default name into the database when the user
    // only changed icon/color without renaming the category.
    final unchangedDefault =
        edit != null && edit.isDefault && typed == _initialShownName;
    final persistedName = unchangedDefault ? edit.name : typed;
    final persistedIsDefault = unchangedDefault;

    final existing = ref.read(categoriesProvider);
    final duplicate = existing.any(
      (c) =>
          c.isIncome == _isIncome &&
          c.id != edit?.id &&
          (c.name.trim().toLowerCase() == persistedName.toLowerCase() ||
              localizedCategoryName(c, l10n).trim().toLowerCase() ==
                  typed.toLowerCase()),
    );
    if (duplicate) {
      setState(() => _nameError = l10n.categoriesErrDuplicate);
      return;
    }
    final commands = ref.commands;
    final cat = edit != null
        ? edit.copyWith(
            name: persistedName,
            iconCode: _selectedIcon,
            colorValue: _selectedColor,
            isDefault: persistedIsDefault,
          )
        : Category(
            id: '',
            name: persistedName,
            iconCode: _selectedIcon,
            colorValue: _selectedColor,
            isIncome: _isIncome,
          );

    final saved = edit != null
        ? await commands.updateCategory(cat)
        : await commands.addCategory(cat);
    if (saved && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final edit = widget.catToEdit;
    final theme = Theme.of(context);
    final commands = ref.commands;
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
              edit != null ? l10n.categoriesEditTitle : l10n.categoriesNewTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              decoration: InputDecoration(
                labelText: l10n.categoriesNameLabel,
                hintText: l10n.categoriesNameHint,
                errorText: _nameError,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.categoriesSelectIcon,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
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
                  label: l10n.iconOptionLabel(
                    idx + 1,
                    widget.iconOptions.length,
                  ),
                  excludeSemantics: true,
                  onTap: selectIcon,
                  child: Material(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: selectIcon,
                      child: Padding(
                        padding: const EdgeInsets.all(13),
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
            Text(
              l10n.categoriesColorPalette,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            ColorSwatchPicker(
              selected: _selectedColor,
              onChanged: (value) => setState(() => _selectedColor = value),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              onPressed: _save,
              child: Text(
                edit != null
                    ? l10n.categoriesUpdateButton
                    : l10n.categoriesAddTooltip,
              ),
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
                      l10n.categoriesDeleteAction,
                      style: TextStyle(color: context.expenseColor),
                    ),
                    onPressed: () async {
                      final categories = ref.read(categoriesProvider);
                      final targetId = edit.isIncome
                          ? SeedData.otherIncomeId
                          : SeedData.otherExpenseId;
                      final targetCat = categories.byId(targetId);
                      final targetName = targetCat != null
                          ? localizedCategoryName(targetCat, l10n)
                          : (edit.isIncome
                                ? l10n.catOtherIncome
                                : l10n.catOther);
                      final shownName = localizedCategoryName(edit, l10n);
                      final ok = await confirmDestructive(
                        context,
                        title: l10n.categoriesDeleteTitle,
                        message: l10n.categoriesDeleteMessage(
                          shownName,
                          targetName,
                        ),
                        confirmLabel: l10n.actionDelete,
                      );
                      if (!ok) return;
                      final error = await commands.deleteCategory(edit.id);
                      if (error != null) {
                        showNotice(
                          widget.messenger,
                          error,
                          kind: NoticeKind.error,
                        );
                        return;
                      }
                      if (context.mounted) Navigator.pop(context);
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
