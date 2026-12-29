import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/features/transactions/presentation/widgets/calc_amount_input.dart';
import 'package:coinpath/features/transactions/presentation/widgets/amount_expression_controller.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/features/templates/presentation/template_selector.dart';
import 'package:coinpath/features/templates/presentation/template_editor_sheet.dart';
import 'package:coinpath/features/templates/presentation/templates_view.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/field_label.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/app_dropdown.dart';
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Values to prefill a new transaction with.
class TransactionDraft {
  const TransactionDraft({
    required this.title,
    required this.date,
    this.amount,
    this.categoryId,
    this.accountId,
  });

  final String title;
  final DateTime date;
  final double? amount;
  final String? categoryId;
  final String? accountId;
}

class AddEditTransactionView extends ConsumerStatefulWidget {
  final TransactionItem? transactionToEdit;
  final TransactionType? initialType;

  const AddEditTransactionView({
    super.key,
    this.transactionToEdit,
    this.initialType,
    this.draft,
    this.onSaved,
  });

  final TransactionDraft? draft;

  /// Called once, after the first successful save of a new transaction.
  final VoidCallback? onSaved;

  @override
  ConsumerState<AddEditTransactionView> createState() =>
      _AddEditTransactionViewState();
}

class _AddEditTransactionViewState
    extends ConsumerState<AddEditTransactionView> {
  late TransactionType _selectedType;
  late TextEditingController _titleController;
  late AmountExpressionController _amountController;
  late TextEditingController _notesController;
  late TextEditingController _personController;
  late TextEditingController _placeController;
  late TextEditingController _tagInputController;

  String? _selectedAccountId;
  String? _selectedToAccountId;
  String? _selectedCategoryId;
  late DateTime _selectedDate;
  List<String> _tags = [];
  bool _hasAttachment = false;
  bool _rapidMultiEntry = false;
  double _resolvedAmount = 0.0;
  bool _saving = false; // guards against double-tap creating duplicates
  bool _reportedSave = false;
  bool _wasDirty = false;

  void _syncDirtyState() {
    if (!mounted) return;
    final dirty = _hasUnsavedChanges;
    if (dirty != _wasDirty) {
      setState(() => _wasDirty = dirty);
    }
  }

  @override
  void initState() {
    super.initState();
    final edit = widget.transactionToEdit;
    _selectedType = edit?.type ?? widget.initialType ?? TransactionType.expense;
    _titleController = TextEditingController(
      text: edit?.title ?? widget.draft?.title ?? '',
    );
    // Wallet-style: starts at 0.00 and digits enter from the right.
    _amountController = AmountExpressionController(
      amount: edit?.amount ?? widget.draft?.amount,
      decimals: ref.read(moneyProvider).decimals,
    );
    _resolvedAmount = edit?.amount ?? widget.draft?.amount ?? 0.0;
    _notesController = TextEditingController(text: edit?.notes ?? '');
    _personController = TextEditingController(text: edit?.person ?? '');
    _placeController = TextEditingController(text: edit?.place ?? '');
    _tagInputController = TextEditingController();

    _selectedAccountId = edit?.accountId ?? widget.draft?.accountId;
    _selectedToAccountId = edit?.toAccountId;
    _selectedCategoryId = edit?.categoryId ?? widget.draft?.categoryId;
    _selectedDate = edit?.date ?? widget.draft?.date ?? DateTime.now();
    _tags = edit != null ? List.from(edit.tags) : [];
    _hasAttachment = edit?.hasAttachment ?? false;

    for (final c in [
      _titleController,
      _notesController,
      _personController,
      _placeController,
    ]) {
      c.addListener(_syncDirtyState);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final accounts = ref.read(accountsProvider);
    final categories = ref.read(categoriesProvider);
    if (_selectedAccountId == null && accounts.isNotEmpty) {
      _selectedAccountId = accounts.first.id;
    }
    if ((_selectedToAccountId == null ||
            _selectedToAccountId == _selectedAccountId) &&
        accounts.length > 1) {
      final fallback = accounts.firstWhere(
        (a) => a.id != _selectedAccountId,
        orElse: () => accounts[1],
      );
      _selectedToAccountId = fallback.id;
    }
    if (_selectedCategoryId == null && categories.isNotEmpty) {
      final matching = categories.where(
        (c) => c.isIncome == (_selectedType == TransactionType.income),
      );
      _selectedCategoryId = matching.isNotEmpty
          ? matching.first.id
          : categories.first.id;
    }
  }

  @override
  void dispose() {
    for (final c in [
      _titleController,
      _notesController,
      _personController,
      _placeController,
    ]) {
      c.removeListener(_syncDirtyState);
    }
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _personController.dispose();
    _placeController.dispose();
    _tagInputController.dispose();
    super.dispose();
  }

  void _applyTemplate(TransactionTemplate tmpl) {
    final accounts = ref.read(accountsProvider);
    final categories = ref.read(categoriesProvider);
    setState(() {
      _titleController.text = tmpl.title;
      _amountController.setAmount(tmpl.amount);
      _resolvedAmount = tmpl.amount;
      _selectedType = tmpl.type;
      _selectedAccountId = accounts.any((a) => a.id == tmpl.accountId)
          ? tmpl.accountId
          : null;
      _selectedCategoryId = categories.any((c) => c.id == tmpl.categoryId)
          ? tmpl.categoryId
          : null;
      _notesController.text = tmpl.notes;
    });
  }

  void _addTag(String tag) {
    final clean = tag.trim();
    if (clean.isNotEmpty && !_tags.contains(clean)) {
      setState(() {
        _tags.add(clean);
        _tagInputController.clear();
      });
    }
  }

  void _warn(String message) {
    showNotice(ScaffoldMessenger.of(context), message, kind: NoticeKind.error);
  }

  bool get _hasUnsavedChanges {
    final edit = widget.transactionToEdit;
    final title = _titleController.text.trim();
    final notes = _notesController.text.trim();
    final person = _personController.text.trim();
    final place = _placeController.text.trim();
    if (edit == null) {
      return title != (widget.draft?.title ?? '') ||
          _resolvedAmount != (widget.draft?.amount ?? 0) ||
          notes.isNotEmpty ||
          person.isNotEmpty ||
          place.isNotEmpty ||
          _tags.isNotEmpty ||
          _hasAttachment;
    }
    final effectiveToAccountId = _selectedType == TransactionType.transfer
        ? _selectedToAccountId
        : null;
    final decimals = _amountController.decimals;
    return title != edit.title ||
        Money.roundTo(_resolvedAmount, decimals) !=
            Money.roundTo(edit.amount, decimals) ||
        _selectedType != edit.type ||
        _selectedAccountId != edit.accountId ||
        effectiveToAccountId != edit.toAccountId ||
        _selectedCategoryId != edit.categoryId ||
        _selectedDate != edit.date ||
        notes != edit.notes ||
        person != (edit.person ?? '') ||
        place != (edit.place ?? '') ||
        !listEquals(_tags, edit.tags) ||
        _hasAttachment != edit.hasAttachment;
  }

  Future<void> _confirmDiscard() async {
    final l10n = context.l10n;
    final discard = await confirmDestructive(
      context,
      title: l10n.txFormDiscardTitle,
      message: l10n.txFormDiscardMessage,
      confirmLabel: l10n.actionDiscard,
    );
    if (discard && mounted) {
      setState(() => _saving = true);
      Navigator.of(context).pop();
    }
  }

  Future<void> _saveTransaction() async {
    if (_saving) return;
    final l10n = context.l10n;

    final edit = widget.transactionToEdit;
    final allowEmptyTitle = edit != null && edit.title.trim().isEmpty;
    final title = _titleController.text.trim();
    if (title.isEmpty && !allowEmptyTitle) return _warn(l10n.txErrEnterTitle);
    final total = _amountController.total;
    if (total == null) {
      return _warn(l10n.txErrInvalidCalc);
    }
    if (total <= 0) return _warn(l10n.txErrEnterAmount);
    final accounts = ref.read(accountsProvider);
    if (_selectedAccountId == null ||
        !accounts.any((a) => a.id == _selectedAccountId)) {
      return _warn(l10n.txErrSelectAccount);
    }
    if (_selectedType == TransactionType.transfer) {
      if (_selectedToAccountId == null ||
          !accounts.any((a) => a.id == _selectedToAccountId)) {
        return _warn(l10n.txErrSelectDestAccount);
      }
      if (_selectedAccountId == _selectedToAccountId) {
        return _warn(l10n.txErrSameAccount);
      }
    }

    final commands = ref.commands;
    final categories = ref.read(categoriesProvider);
    final isEditing = edit != null;

    final validCategoryId =
        (_selectedCategoryId != null &&
            categories.any((c) => c.id == _selectedCategoryId))
        ? _selectedCategoryId!
        : (() {
            final matching = categories.where(
              (c) => c.isIncome == (_selectedType == TransactionType.income),
            );
            return matching.isNotEmpty
                ? matching.first.id
                : (categories.isNotEmpty ? categories.first.id : 'general');
          })();

    final item = TransactionItem(
      id: isEditing ? edit.id : '',
      title: title,
      amount: Money.roundTo(total, _amountController.decimals),
      type: _selectedType,
      accountId: _selectedAccountId!,
      toAccountId: _selectedType == TransactionType.transfer
          ? _selectedToAccountId
          : null,
      categoryId: validCategoryId,
      date: _selectedDate,
      notes: _notesController.text.trim(),
      tags: List<String>.of(_tags), // copy: the form keeps editing its own list
      person: _personController.text.trim().isNotEmpty
          ? _personController.text.trim()
          : null,
      place: _placeController.text.trim().isNotEmpty
          ? _placeController.text.trim()
          : null,
      hasAttachment: _hasAttachment,
      // Editing used to silently reset this flag to false.
      isRecurring: edit?.isRecurring ?? false,
    );

    setState(() => _saving = true);
    try {
      if (isEditing) {
        await commands.updateTransaction(item);
        if (mounted) Navigator.pop(context);
      } else {
        final outcome = await commands.importTransactions([item]);
        // Keep the form, and whatever supplied the draft, if nothing was
        // written. The app reports the failure itself.
        if (!outcome.saved) return;
        if (!_reportedSave) {
          _reportedSave = true;
          widget.onSaved?.call();
        }
        if (!mounted) return;
        if (_rapidMultiEntry) {
          // Clear specifics but preserve account, category, and date.
          setState(() {
            _titleController.clear();
            _amountController.reset();
            _resolvedAmount = 0.0;
            _notesController.clear();
            _personController.clear();
            _placeController.clear();
            _tagInputController.clear();
            _tags.clear();
            _hasAttachment = false;
            _wasDirty = false;
          });
          showNotice(
            ScaffoldMessenger.of(context),
            l10n.txFormSavedNext,
            kind: NoticeKind.success,
          );
        } else {
          Navigator.pop(context);
        }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Accounts as dropdown choices, each with its icon and current balance.
  List<AppDropdownItem<String>> _accountChoices(
    BuildContext context,
    WidgetRef ref,
  ) {
    final l10n = context.l10n;
    final accounts = ref.watch(accountsProvider);
    final money = ref.watch(moneyProvider);
    return [
      for (final acc in accounts)
        AppDropdownItem(
          value: acc.id,
          label: localizedAccountName(acc, l10n),
          icon: AppIcons.resolve(acc.iconCode),
          color: Color(acc.colorValue),
          detail: money.format(acc.balance),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tag = context.activeLanguageTag;
    final commands = ref.commands;
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final templates = ref.watch(templatesProvider);
    final money = ref.watch(moneyProvider);
    final payeeSuggestions = ref.watch(frequentPayeesProvider);
    final theme = Theme.of(context);
    final isEditing = widget.transactionToEdit != null;
    final frequentPayees = payeeSuggestions;

    final eligibleCategories = categories.where((c) {
      if (_selectedType == TransactionType.income) return c.isIncome;
      if (_selectedType == TransactionType.expense) return !c.isIncome;
      return true;
    }).toList();

    return PopScope(
      canPop: _saving || !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? l10n.txFormEditTitle : l10n.txFormNewTitle),
          actions: [
            if (!isEditing && templates.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.flash_on),
                tooltip: l10n.templatesTitle,
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    builder: (_) =>
                        TemplateSelectorSheet(onSelected: _applyTemplate),
                  );
                },
              ),
            if (isEditing)
              IconButton(
                tooltip: l10n.txFormDeleteTooltip,
                icon: Icon(Icons.delete_outline, color: context.expenseColor),
                onPressed: _saving
                    ? null
                    : () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog.adaptive(
                            title: Text(ctx.l10n.txFormDeleteTitle),
                            content: Text(ctx.l10n.txFormDeleteMessage),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text(ctx.l10n.actionCancel),
                              ),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: ctx.expenseColor,
                                ),
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text(ctx.l10n.actionDelete),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true && context.mounted && !_saving) {
                          final deleted = widget.transactionToEdit!;
                          final messenger = ScaffoldMessenger.of(context);
                          setState(() => _saving = true);
                          try {
                            await commands.deleteTransaction(deleted.id);
                            showUndoSnackBar(
                              messenger,
                              l10n.txFormDeleted,
                              () => commands.addTransaction(deleted),
                              actionLabel: l10n.actionUndo,
                            );
                            if (context.mounted) Navigator.pop(context);
                          } finally {
                            if (mounted) setState(() => _saving = false);
                          }
                        }
                      },
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: context.scrollPadding(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _buildTypeTab(
                      l10n.txTypeExpense,
                      TransactionType.expense,
                      context.expenseColor,
                    ),
                    _buildTypeTab(
                      l10n.txTypeIncome,
                      TransactionType.income,
                      context.incomeColor,
                    ),
                    _buildTypeTab(
                      l10n.txTypeTransfer,
                      TransactionType.transfer,
                      context.transferColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              CalcAmountInput(
                controller: _amountController,
                currencySymbol: money.symbol,
                onAmountChanged: (val) {
                  setState(() => _resolvedAmount = val);
                },
              ),
              const SizedBox(height: 20),

              FieldLabel(l10n.txFormTitlePayee),
              const SizedBox(height: 8),
              Semantics(
                label: l10n.txFormTitlePayeeA11y,
                child: TextField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText:
                        isEditing &&
                            widget.transactionToEdit!.title.trim().isEmpty
                        ? l10n.csvImportedItem
                        : l10n.txFormTitleHint,
                    prefixIcon: const Icon(Icons.edit_note),
                  ),
                ),
              ),

              if (frequentPayees.isNotEmpty) ...[
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: frequentPayees.map((name) {
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: ActionChip(
                          label: Text(name),
                          avatar: const Icon(Icons.history, size: 14),
                          onPressed: () {
                            _titleController.text = name;
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
              const SizedBox(height: 20),

              if (_selectedType != TransactionType.transfer) ...[
                FieldLabel(l10n.txFormCategory),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: eligibleCategories.map((cat) {
                    final isSelected = _selectedCategoryId == cat.id;
                    final catColor = Color(cat.colorValue);
                    return ChoiceChip(
                      showCheckmark: false,
                      label: Text(localizedCategoryName(cat, l10n)),
                      avatar: Icon(
                        AppIcons.resolve(cat.iconCode),
                        size: 16,
                        color: isSelected
                            ? AppColors.onColor(catColor)
                            : catColor,
                      ),
                      selected: isSelected,
                      selectedColor: catColor,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedCategoryId = cat.id);
                        }
                      },
                      labelStyle: TextStyle(
                        color: isSelected
                            ? AppColors.onColor(catColor)
                            : theme.textTheme.bodyMedium?.color,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
              ],

              FieldLabel(
                _selectedType == TransactionType.transfer
                    ? l10n.txFormSourceAccount
                    : l10n.txFormAccount,
              ),
              const SizedBox(height: 8),
              AppDropdown<String>(
                key: ValueKey('from-$_selectedAccountId'),
                semanticLabel: _selectedType == TransactionType.transfer
                    ? l10n.txFormSourceAccount
                    : l10n.txFormAccount,
                value: accounts.any((a) => a.id == _selectedAccountId)
                    ? _selectedAccountId
                    : null,
                items: _accountChoices(context, ref),
                onChanged: (val) => setState(() => _selectedAccountId = val),
              ),
              const SizedBox(height: 16),

              if (_selectedType == TransactionType.transfer) ...[
                FieldLabel(l10n.txFormDestAccount),
                const SizedBox(height: 8),
                AppDropdown<String>(
                  key: ValueKey('to-$_selectedToAccountId'),
                  semanticLabel: l10n.txFormDestAccount,
                  value: accounts.any((a) => a.id == _selectedToAccountId)
                      ? _selectedToAccountId
                      : null,
                  items: _accountChoices(context, ref),
                  onChanged: (val) =>
                      setState(() => _selectedToAccountId = val),
                ),
                const SizedBox(height: 16),
              ],

              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      button: true,
                      label: l10n.txFormDateA11y(
                        DateText.date(_selectedDate, locale: tag),
                      ),
                      excludeSemantics: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: _selectedDate.year < 1990
                                ? DateTime(_selectedDate.year)
                                : DateTime(1990),
                            lastDate: _selectedDate.year > 2100
                                ? DateTime(_selectedDate.year, 12, 31)
                                : DateTime(2100),
                          );
                          if (picked != null && mounted) {
                            setState(() {
                              _selectedDate = DateTime(
                                picked.year,
                                picked.month,
                                picked.day,
                                _selectedDate.hour,
                                _selectedDate.minute,
                              );
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 18),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  DateText.date(_selectedDate, locale: tag),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Semantics(
                      button: true,
                      label: l10n.txFormTimeA11y(
                        DateText.time(context, _selectedDate, locale: tag),
                      ),
                      excludeSemantics: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(_selectedDate),
                          );
                          if (picked != null && mounted) {
                            setState(() {
                              _selectedDate = DateTime(
                                _selectedDate.year,
                                _selectedDate.month,
                                _selectedDate.day,
                                picked.hour,
                                picked.minute,
                              );
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.access_time, size: 18),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  DateText.time(
                                    context,
                                    _selectedDate,
                                    locale: tag,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Theme(
                data: theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  initiallyExpanded:
                      _personController.text.isNotEmpty ||
                      _placeController.text.isNotEmpty ||
                      _tags.isNotEmpty,
                  title: Text(
                    l10n.txFormAdditionalDetails,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  tilePadding: EdgeInsets.zero,
                  children: [
                    Semantics(
                      label: l10n.txFormNotes,
                      child: TextField(
                        controller: _notesController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: l10n.txFormNotesHint,
                          prefixIcon: const Icon(Icons.notes),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            label: l10n.txFormPerson,
                            child: TextField(
                              controller: _personController,
                              decoration: InputDecoration(
                                hintText: l10n.txFormPersonHint,
                                prefixIcon: const Icon(Icons.person_outline),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Semantics(
                            label: l10n.txFormPlace,
                            child: TextField(
                              controller: _placeController,
                              decoration: InputDecoration(
                                hintText: l10n.txFormPlaceHint,
                                prefixIcon: const Icon(Icons.place_outlined),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            label: l10n.txFormNewTag,
                            child: TextField(
                              controller: _tagInputController,
                              decoration: InputDecoration(
                                hintText: l10n.txFormAddTagHint,
                                prefixIcon: const Icon(Icons.label_outline),
                              ),
                              onSubmitted: _addTag,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          tooltip: l10n.txFormAddTagTooltip,
                          icon: const Icon(Icons.add),
                          onPressed: () => _addTag(_tagInputController.text),
                        ),
                      ],
                    ),
                    if (_tags.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: _tags.map((tagName) {
                          return Chip(
                            label: Text('#$tagName'),
                            onDeleted: () =>
                                setState(() => _tags.remove(tagName)),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.txFormHasAttachment),
                      secondary: const Icon(Icons.attach_file),
                      value: _hasAttachment,
                      onChanged: (val) => setState(() => _hasAttachment = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (!isEditing) ...[
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    l10n.txFormRapidTitle,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(l10n.txFormRapidSubtitle),
                  value: _rapidMultiEntry,
                  onChanged: (val) =>
                      setState(() => _rapidMultiEntry = val ?? false),
                ),
                const SizedBox(height: 16),
              ],

              if (!isEditing && _selectedType != TransactionType.transfer) ...[
                OutlinedButton.icon(
                  icon: const Icon(Icons.bookmark_border, size: 18),
                  label: Text(l10n.txFormSaveAsTemplate),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () async {
                    final saved = await showTemplateEditor(
                      context,
                      prefill: TransactionTemplate(
                        id: '',
                        name: _titleController.text.trim(),
                        title: _titleController.text.trim(),
                        amount: _resolvedAmount,
                        type: _selectedType,
                        accountId: _selectedAccountId ?? '',
                        categoryId: _selectedCategoryId ?? '',
                        notes: _notesController.text.trim(),
                      ),
                    );
                    if (saved == true && context.mounted) {
                      final navigator = Navigator.of(context);
                      showNotice(
                        ScaffoldMessenger.of(context),
                        l10n.txFormTemplateSaved,
                        kind: NoticeKind.success,
                        actionLabel: l10n.actionManage,
                        onAction: () => navigator.push(
                          MaterialPageRoute<void>(
                            builder: (_) => const TemplatesView(),
                          ),
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],

              PrimaryButton(
                height: 56,
                onPressed: _saving ? null : _saveTransaction,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Text(
                        isEditing
                            ? l10n.actionSaveChanges
                            : (_rapidMultiEntry
                                  ? l10n.txFormSaveAndAdd
                                  : l10n.txFormSaveTransaction),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeTab(String label, TransactionType type, Color color) {
    final isSelected = _selectedType == type;
    void selectTab() {
      setState(() {
        _selectedType = type;
        final accounts = ref.read(accountsProvider);
        if (type == TransactionType.transfer &&
            accounts.length > 1 &&
            (_selectedToAccountId == null ||
                _selectedToAccountId == _selectedAccountId)) {
          _selectedToAccountId = accounts
              .firstWhere(
                (a) => a.id != _selectedAccountId,
                orElse: () => accounts[1],
              )
              .id;
        }
        final eligible = ref
            .read(categoriesProvider)
            .where(
              (c) => c.isIncome == (_selectedType == TransactionType.income),
            )
            .toList();
        if (eligible.isNotEmpty) {
          _selectedCategoryId = eligible.first.id;
        }
      });
    }

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: context.l10n.txFormTypeA11y(label),
        excludeSemantics: true,
        onTap: selectTab,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: selectTab,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              constraints: const BoxConstraints(minHeight: 48),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              decoration: BoxDecoration(
                color: isSelected ? color : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.onColor(color)
                        : Theme.of(context).textTheme.bodyMedium?.color,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
