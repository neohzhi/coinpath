import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/features/templates/domain/template_rules.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/core/widgets/app_dropdown.dart';

/// Opens the template editor. Pass [template] to edit one, or [prefill] to
/// start a new template from existing values (e.g. the transaction form).
/// Completes with `true` when a template was saved.
Future<bool?> showTemplateEditor(
  BuildContext context, {
  TransactionTemplate? template,
  TransactionTemplate? prefill,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => TemplateEditorSheet(template: template, prefill: prefill),
  );
}

class TemplateEditorSheet extends ConsumerStatefulWidget {
  const TemplateEditorSheet({super.key, this.template, this.prefill});

  final TransactionTemplate? template;
  final TransactionTemplate? prefill;

  @override
  ConsumerState<TemplateEditorSheet> createState() =>
      _TemplateEditorSheetState();
}

class _TemplateEditorSheetState extends ConsumerState<TemplateEditorSheet> {
  late final TextEditingController _name;
  late final TextEditingController _payee;
  late final MoneyEditingController _amount;
  late final TextEditingController _notes;

  late TransactionType _type;
  String? _accountId;
  String? _categoryId;

  Map<TemplateField, String> _errors = {};
  String? _formError; // problem reported by the controller after the local checks passed
  bool _showErrors = false;
  bool _saving = false;

  bool get _isEditing => widget.template != null;

  @override
  void initState() {
    super.initState();
    final source = widget.template ?? widget.prefill;
    final state = ref.read(appControllerProvider);
    _name = TextEditingController(text: source?.name ?? '');
    _payee = TextEditingController(
      text: source == null || source.title == source.name ? '' : source.title,
    );
    _amount = MoneyEditingController(
      amount: source != null && source.amount > 0 ? source.amount : null,
      decimals: ref.read(moneyProvider).decimals,
    );
    _notes = TextEditingController(text: source?.notes ?? '');
    _type = source == null || source.type == TransactionType.transfer
        ? TransactionType.expense
        : source.type;

    _accountId = state.accounts.any((a) => a.id == source?.accountId)
        ? source!.accountId
        : (source == null && state.accounts.isNotEmpty
              ? state.accounts.first.id
              : null);
    _categoryId =
        state.categories.any(
          (c) =>
              c.id == source?.categoryId &&
              c.isIncome == (_type == TransactionType.income),
        )
        ? source!.categoryId
        : null;

    // A stored template whose account/category was deleted opens with the
    // problems already visible, so the fix is obvious.
    if (widget.template != null) {
      _errors = templateIssues(
        _draft(),
        accounts: state.accounts,
        categories: state.categories,
      );
      _showErrors = _errors.isNotEmpty;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _payee.dispose();
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  TransactionTemplate _draft() {
    return TransactionTemplate(
      id: widget.template?.id ?? '',
      name: _name.text,
      title: _payee.text,
      amount: _amount.amount ?? 0,
      type: _type,
      accountId: _accountId ?? '',
      categoryId: _categoryId ?? '',
      notes: _notes.text,
      sortOrder: widget.template?.sortOrder ?? 0,
    );
  }

  Map<TemplateField, String> _validate() {
    final state = ref.read(appControllerProvider);
    final errors = validateTemplate(
      _draft(),
      existing: state.templates,
      accounts: state.accounts,
      categories: state.categories,
    );
    if (_categoryId == null && !errors.containsKey(TemplateField.category)) {
      errors[TemplateField.category] = 'Pick a category';
    }
    if (_accountId == null && !errors.containsKey(TemplateField.account)) {
      errors[TemplateField.account] = 'Pick an account';
    }
    return errors;
  }

  void _revalidate() {
    if (_showErrors) setState(() => _errors = _validate());
  }

  Future<void> _save() async {
    if (_saving) return;
    final errors = _validate();
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _showErrors = true;
        _formError = null;
      });
      return;
    }
    setState(() {
      _saving = true;
      _formError = null;
    });
    final error = await ref.commands.saveTemplate(_draft());
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _saving = false;
        _formError = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final matching = categories
        .where((c) => c.isIncome == (_type == TransactionType.income))
        .toList();
    final issues = widget.template == null
        ? const <TemplateField, String>{}
        : templateIssues(
            widget.template!,
            accounts: accounts,
            categories: categories,
          );

    String? err(TemplateField f) => _showErrors ? _errors[f] : null;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, context.sheetBottomPadding()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              _isEditing ? 'Edit template' : 'New template',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'A template fills in a transaction for you so you can log it in one tap.',
            style: theme.textTheme.bodySmall,
          ),
          if (issues.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.warningColor.withAlpha(28),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.warningColor.withAlpha(120)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: context.warningColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This template needs attention before it can be used: ${issues.values.join(' ')}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),

          TextField(
            controller: _name,
            maxLength: kMaxTemplateNameLength,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => _revalidate(),
            decoration: InputDecoration(
              labelText: 'Template name',
              hintText: 'e.g. Morning coffee',
              errorText: err(TemplateField.name),
            ),
          ),
          const SizedBox(height: 12),

          Semantics(
            label: 'Transaction type',
            child: SegmentedButton<TransactionType>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
              segments: const [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text('Expense'),
                  icon: Icon(Icons.arrow_downward),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text('Income'),
                  icon: Icon(Icons.arrow_upward),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                // A category only fits one direction; clear it instead of keeping a mismatch.
                final stillValid = categories.any(
                  (c) =>
                      c.id == _categoryId &&
                      c.isIncome == (_type == TransactionType.income),
                );
                if (!stillValid) _categoryId = null;
                _revalidate();
              }),
            ),
          ),
          if (err(TemplateField.type) != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                err(TemplateField.type)!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: 12),

          MoneyField(
            controller: _amount,
            label: 'Amount',
            textInputAction: TextInputAction.next,
            errorText: err(TemplateField.amount),
            onChanged: (_) => _revalidate(),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _payee,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Payee or description (optional)',
              helperText:
                  'Shown on the transaction. Defaults to the template name.',
            ),
          ),
          const SizedBox(height: 12),

          AppDropdown<String>(
            key: ValueKey('account-$_accountId'),
            label: 'Account',
            errorText: err(TemplateField.account),
            value: accounts.any((a) => a.id == _accountId) ? _accountId : null,
            items: [
              for (final a in accounts)
                AppDropdownItem(
                  value: a.id,
                  label: a.name,
                  icon: AppIcons.resolve(a.iconCode),
                  color: Color(a.colorValue),
                ),
            ],
            onChanged: (v) => setState(() {
              _accountId = v;
              _revalidate();
            }),
          ),
          const SizedBox(height: 12),

          AppDropdown<String>(
            key: ValueKey('category-$_categoryId-${_type.name}'),
            label: 'Category',
            errorText: err(TemplateField.category),
            value: matching.any((c) => c.id == _categoryId)
                ? _categoryId
                : null,
            items: [
              for (final c in matching)
                AppDropdownItem(
                  value: c.id,
                  label: c.name,
                  icon: AppIcons.resolve(c.iconCode),
                  color: Color(c.colorValue),
                ),
            ],
            onChanged: (v) => setState(() {
              _categoryId = v;
              _revalidate();
            }),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _notes,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
          ),

          if (_formError != null) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                _formError!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          ],
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                  ),
                  onPressed: _saving
                      ? null
                      : () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            semanticsLabel: 'Saving',
                          ),
                        )
                      : Text(_isEditing ? 'Save changes' : 'Save template'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
