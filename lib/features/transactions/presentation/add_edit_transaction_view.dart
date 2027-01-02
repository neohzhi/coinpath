import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoButton,
        CupertinoDatePicker,
        CupertinoDatePickerMode,
        showCupertinoModalPopup;
import 'package:flutter/foundation.dart' hide Category;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/features/transactions/presentation/widgets/calc_amount_input.dart';
import 'package:coinpath/features/transactions/presentation/widgets/amount_expression_controller.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/features/templates/presentation/template_selector.dart';
import 'package:coinpath/features/templates/presentation/template_editor_sheet.dart';
import 'package:coinpath/features/templates/presentation/templates_view.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/widgets/field_label.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/app_dropdown.dart';
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/l10n/app_localizations.dart';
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
  static const int _maxInlineCategories = 16;

  late TransactionType _selectedType;
  late TextEditingController _titleController;
  late AmountExpressionController _amountController;
  late TextEditingController _notesController;
  late TextEditingController _personController;
  late TextEditingController _placeController;
  late TextEditingController _tagInputController;
  final ScrollController _scrollController = ScrollController();

  String? _selectedAccountId;
  String? _selectedToAccountId;
  String? _selectedCategoryId;
  final Map<TransactionType, String> _categoryByType = {};
  String? _amountError;
  String? _accountError;
  String? _toAccountError;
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
    if (_selectedType != TransactionType.transfer &&
        _selectedCategoryId != null) {
      _categoryByType[_selectedType] = _selectedCategoryId!;
    }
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
    if (_selectedType != TransactionType.transfer &&
        _selectedCategoryId != null) {
      _categoryByType.putIfAbsent(_selectedType, () => _selectedCategoryId!);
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
    _scrollController.dispose();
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
      if (_selectedType != TransactionType.transfer &&
          _selectedCategoryId != null) {
        _categoryByType[_selectedType] = _selectedCategoryId!;
      }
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

  String _defaultTitleFallback(
    AppLocalizations l10n,
    List<Account> accounts,
    List<Category> categories,
  ) {
    if (_selectedType == TransactionType.transfer) {
      for (final a in accounts) {
        if (a.id == _selectedToAccountId) {
          return l10n.txDefaultTransferTo(localizedAccountName(a, l10n));
        }
      }
      return l10n.txTypeTransfer;
    }
    for (final c in categories) {
      if (c.id == _selectedCategoryId) {
        return localizedCategoryName(c, l10n);
      }
    }
    final matching = categories.where(
      (c) => c.isIncome == (_selectedType == TransactionType.income),
    );
    if (matching.isNotEmpty) {
      return localizedCategoryName(matching.first, l10n);
    }
    return l10n.txTileCategoryFallback;
  }

  Future<void> _showCupertinoPicker({
    required CupertinoDatePickerMode mode,
    required DateTime initialDateTime,
    DateTime? minimumDate,
    DateTime? maximumDate,
  }) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    var temp = initialDateTime;
    final confirmed = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (popupContext) => Material(
        color: theme.colorScheme.surface,
        borderRadius: AppRadii.sheetTop,
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.pop(popupContext, false),
                    child: Text(l10n.actionCancel),
                  ),
                  CupertinoButton(
                    onPressed: () => Navigator.pop(popupContext, true),
                    child: Text(
                      l10n.onboardingDone,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const Divider(height: 1),
              SizedBox(
                height: 216,
                child: CupertinoDatePicker(
                  mode: mode,
                  initialDateTime: initialDateTime,
                  minimumDate: minimumDate,
                  maximumDate: maximumDate,
                  onDateTimeChanged: (value) => temp = value,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed == true && mounted) {
      setState(() {
        _selectedDate = mode == CupertinoDatePickerMode.date
            ? DateTime(
                temp.year,
                temp.month,
                temp.day,
                _selectedDate.hour,
                _selectedDate.minute,
              )
            : DateTime(
                _selectedDate.year,
                _selectedDate.month,
                _selectedDate.day,
                temp.hour,
                temp.minute,
              );
      });
    }
  }

  Future<void> _pickDate() async {
    final firstDate = _selectedDate.year < 1990
        ? DateTime(_selectedDate.year)
        : DateTime(1990);
    final lastDate = _selectedDate.year > 2100
        ? DateTime(_selectedDate.year, 12, 31)
        : DateTime(2100);
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      await _showCupertinoPicker(
        mode: CupertinoDatePickerMode.date,
        initialDateTime: _selectedDate,
        minimumDate: firstDate,
        maximumDate: lastDate,
      );
      return;
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: firstDate,
      lastDate: lastDate,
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
  }

  Future<void> _pickTime() async {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      await _showCupertinoPicker(
        mode: CupertinoDatePickerMode.time,
        initialDateTime: _selectedDate,
      );
      return;
    }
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
  }

  Future<void> _saveTransaction() async {
    if (_saving) return;
    final l10n = context.l10n;

    final edit = widget.transactionToEdit;
    final accounts = ref.read(accountsProvider);
    final categories = ref.read(categoriesProvider);

    final total = _amountController.total;
    String? amountError;
    String? accountError;
    String? toAccountError;

    if (total == null) {
      amountError = l10n.txErrInvalidCalc;
    } else if (total <= 0) {
      amountError = l10n.txErrEnterAmount;
    }
    if (_selectedAccountId == null ||
        !accounts.any((a) => a.id == _selectedAccountId)) {
      accountError = l10n.txErrSelectAccount;
    }
    if (_selectedType == TransactionType.transfer) {
      if (_selectedToAccountId == null ||
          !accounts.any((a) => a.id == _selectedToAccountId)) {
        toAccountError = l10n.txErrSelectDestAccount;
      } else if (_selectedAccountId == _selectedToAccountId) {
        toAccountError = l10n.txErrSameAccount;
      }
    }

    if (amountError != null || accountError != null || toAccountError != null) {
      setState(() {
        _amountError = amountError;
        _accountError = accountError;
        _toAccountError = toAccountError;
      });
      if (amountError != null && _scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
      return;
    }

    setState(() {
      _amountError = null;
      _accountError = null;
      _toAccountError = null;
    });

    final commands = ref.commands;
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

    final rawTitle = _titleController.text.trim();
    final preserveEmptyImportedTitle =
        isEditing && edit.title.trim().isEmpty && rawTitle.isEmpty;
    final title = rawTitle.isEmpty
        ? (preserveEmptyImportedTitle
              ? ''
              : _defaultTitleFallback(l10n, accounts, categories))
        : rawTitle;

    final item = TransactionItem(
      id: isEditing ? edit.id : '',
      title: title,
      amount: Money.roundTo(total!, _amountController.decimals),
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
        final saved = await commands.updateTransaction(item);
        if (saved && mounted) Navigator.pop(context);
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
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final titleFallback = _defaultTitleFallback(l10n, accounts, categories);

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
                    showDragHandle: true,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadii.sheetTop,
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
                        final confirm = await confirmDestructive(
                          context,
                          title: l10n.txFormDeleteTitle,
                          message: l10n.txFormDeleteMessage,
                          confirmLabel: l10n.actionDelete,
                        );
                        if (confirm && context.mounted && !_saving) {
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
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final stackTabs =
                      textScale > 1.3 || constraints.maxWidth < 320;
                  final tabs = [
                    _buildTypeTab(
                      l10n.txTypeExpense,
                      TransactionType.expense,
                      context.expenseColor,
                      expanded: !stackTabs,
                    ),
                    _buildTypeTab(
                      l10n.txTypeIncome,
                      TransactionType.income,
                      context.incomeColor,
                      expanded: !stackTabs,
                    ),
                    _buildTypeTab(
                      l10n.txTypeTransfer,
                      TransactionType.transfer,
                      context.transferColor,
                      expanded: !stackTabs,
                    ),
                  ];
                  return Material(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: AppRadii.mdBorder,
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: stackTabs
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: tabs,
                            )
                          : Row(children: tabs),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              CalcAmountInput(
                controller: _amountController,
                currencySymbol: money.symbol,
                errorText: _amountError,
                autofocus: !isEditing,
                textInputAction: TextInputAction.next,
                onAmountChanged: (val) {
                  setState(() {
                    _resolvedAmount = val;
                    if (_amountError != null) _amountError = null;
                  });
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
                        : l10n.txFormTitleOptionalHint(titleFallback),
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
                _buildCategoryChips(context, eligibleCategories),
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
                errorText: _accountError,
                items: _accountChoices(context, ref),
                onChanged: (val) => setState(() {
                  _selectedAccountId = val;
                  _accountError = null;
                  if (_selectedToAccountId != _selectedAccountId) {
                    _toAccountError = null;
                  }
                }),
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
                  errorText: _toAccountError,
                  items: _accountChoices(context, ref),
                  onChanged: (val) => setState(() {
                    _selectedToAccountId = val;
                    _toAccountError = null;
                  }),
                ),
                if (accounts.length < 2) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          Icons.info_outline,
                          size: 16,
                          color: context.warningColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.txFormTransferNeedTwoAccounts,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: context.warningColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
              ],

              LayoutBuilder(
                builder: (context, constraints) {
                  final stackPickers =
                      textScale > 1.3 || constraints.maxWidth < 340;
                  final dateButton = Semantics(
                    button: true,
                    label: l10n.txFormDateA11y(
                      DateText.date(_selectedDate, locale: tag),
                    ),
                    excludeSemantics: true,
                    onTap: _pickDate,
                    child: Material(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: AppRadii.mdBorder,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        borderRadius: AppRadii.mdBorder,
                        onTap: _pickDate,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 18),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  DateText.date(_selectedDate, locale: tag),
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
                  );
                  final timeButton = Semantics(
                    button: true,
                    label: l10n.txFormTimeA11y(
                      DateText.time(context, _selectedDate, locale: tag),
                    ),
                    excludeSemantics: true,
                    onTap: _pickTime,
                    child: Material(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: AppRadii.mdBorder,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        borderRadius: AppRadii.mdBorder,
                        onTap: _pickTime,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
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
                  );
                  if (stackPickers) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        dateButton,
                        const SizedBox(height: 12),
                        timeButton,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: dateButton),
                      const SizedBox(width: 12),
                      Expanded(child: timeButton),
                    ],
                  );
                },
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
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final personField = Semantics(
                          label: l10n.txFormPerson,
                          child: TextField(
                            controller: _personController,
                            decoration: InputDecoration(
                              hintText: l10n.txFormPersonHint,
                              prefixIcon: const Icon(Icons.person_outline),
                            ),
                          ),
                        );
                        final placeField = Semantics(
                          label: l10n.txFormPlace,
                          child: TextField(
                            controller: _placeController,
                            decoration: InputDecoration(
                              hintText: l10n.txFormPlaceHint,
                              prefixIcon: const Icon(Icons.place_outlined),
                            ),
                          ),
                        );
                        if (constraints.maxWidth < 480 || textScale > 1.2) {
                          return Column(
                            children: [
                              personField,
                              const SizedBox(height: 12),
                              placeField,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: personField),
                            const SizedBox(width: 12),
                            Expanded(child: placeField),
                          ],
                        );
                      },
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
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.txFormHasAttachment),
                      subtitle: Text(l10n.txFormHasAttachmentSubtitle),
                      secondary: const Icon(Icons.receipt_long_outlined),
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
                      borderRadius: AppRadii.mdBorder,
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
            ],
          ),
        ),
        bottomNavigationBar: Material(
          color: theme.colorScheme.surface,
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  12 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: PrimaryButton(
                  height: 52,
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
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChips(
    BuildContext context,
    List<Category> eligibleCategories,
  ) {
    if (eligibleCategories.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final showAllButton = eligibleCategories.length > _maxInlineCategories;
    final visible = showAllButton
        ? eligibleCategories.take(_maxInlineCategories - 1).toList()
        : eligibleCategories;
    if (showAllButton &&
        visible.isNotEmpty &&
        _selectedCategoryId != null &&
        !visible.any((c) => c.id == _selectedCategoryId)) {
      final selectedCat = eligibleCategories.where(
        (c) => c.id == _selectedCategoryId,
      );
      if (selectedCat.isNotEmpty) {
        visible[visible.length - 1] = selectedCat.first;
      }
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final cat in visible)
          Builder(
            builder: (context) {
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
                      : AppColors.iconOnTint(
                          catColor,
                          isDark: theme.brightness == Brightness.dark,
                          tintAlpha: 0,
                          surface: theme.colorScheme.surface,
                        ),
                ),
                selected: isSelected,
                selectedColor: catColor,
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _selectedCategoryId = cat.id;
                      _categoryByType[_selectedType] = cat.id;
                    });
                  }
                },
                labelStyle: TextStyle(
                  color: isSelected
                      ? AppColors.onColor(catColor)
                      : theme.textTheme.bodyMedium?.color,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              );
            },
          ),
        if (showAllButton)
          ActionChip(
            avatar: const Icon(Icons.apps, size: 16),
            label: Text(l10n.txFormAllCategories(eligibleCategories.length)),
            onPressed: () =>
                _showAllCategoriesSheet(context, eligibleCategories),
          ),
      ],
    );
  }

  Future<void> _showAllCategoriesSheet(
    BuildContext context,
    List<Category> categories,
  ) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTop),
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.txFormAllCategories(categories.length),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.actionClose,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected = _selectedCategoryId == cat.id;
                  final catColor = Color(cat.colorValue);
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: catColor.withAlpha(35),
                      child: Icon(
                        AppIcons.resolve(cat.iconCode),
                        size: 18,
                        color: AppColors.iconOnTint(
                          catColor,
                          isDark: theme.brightness == Brightness.dark,
                        ),
                      ),
                    ),
                    title: Text(localizedCategoryName(cat, l10n)),
                    selected: isSelected,
                    trailing: isSelected ? const Icon(Icons.check) : null,
                    onTap: () => Navigator.pop(sheetContext, cat.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() {
        _selectedCategoryId = selected;
        _categoryByType[_selectedType] = selected;
      });
    }
  }

  Widget _buildTypeTab(
    String label,
    TransactionType type,
    Color color, {
    required bool expanded,
  }) {
    final isSelected = _selectedType == type;
    void selectTab() {
      setState(() {
        if (_selectedType != TransactionType.transfer &&
            _selectedCategoryId != null) {
          _categoryByType[_selectedType] = _selectedCategoryId!;
        }
        _selectedType = type;
        _accountError = null;
        _toAccountError = null;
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
        if (type != TransactionType.transfer) {
          final eligible = ref
              .read(categoriesProvider)
              .where((c) => c.isIncome == (type == TransactionType.income))
              .toList();
          if (eligible.isNotEmpty) {
            final remembered = _categoryByType[type];
            final nextId =
                (remembered != null && eligible.any((c) => c.id == remembered))
                ? remembered
                : eligible.first.id;
            _selectedCategoryId = nextId;
            _categoryByType[type] = nextId;
          }
        }
      });
    }

    final tab = Semantics(
      button: true,
      selected: isSelected,
      label: context.l10n.txFormTypeA11y(label),
      excludeSemantics: true,
      onTap: selectTab,
      child: Material(
        color: isSelected ? color : Colors.transparent,
        borderRadius: AppRadii.smBorder,
        clipBehavior: Clip.antiAlias,
        animationDuration: const Duration(milliseconds: 200),
        child: InkWell(
          borderRadius: AppRadii.smBorder,
          onTap: selectTab,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 6,
                ),
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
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

    return expanded ? Expanded(child: tab) : tab;
  }
}
