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
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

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
  bool _initializedIssues = false;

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
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A stored template whose account/category was deleted opens with the
    // problems already visible in the active display language.
    if (!_initializedIssues) {
      _initializedIssues = true;
      if (widget.template != null) {
        final state = ref.read(appControllerProvider);
        _errors = templateIssues(
          _draft(),
          accounts: state.accounts,
          categories: state.categories,
          l10n: context.l10n,
        );
        _showErrors = _errors.isNotEmpty;
      }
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
    return validateTemplate(
      _draft(),
      existing: state.templates,
      accounts: state.accounts,
      categories: state.categories,
      l10n: context.l10n,
    );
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
    final l10n = context.l10n;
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
            l10n: l10n,
          );

    String? err(TemplateField f) => _showErrors ? _errors[f] : null;

    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.fromSTEB(
        20,
        0,
        20,
        context.sheetBottomPadding(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              _isEditing ? l10n.templatesEditTitle : l10n.templatesNewTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(l10n.templatesEditorHint, style: theme.textTheme.bodySmall),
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
                      l10n.templatesIssueBanner(issues.values.join(' ')),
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
              labelText: l10n.templatesNameLabel,
              hintText: l10n.templatesNameHint,
              errorText: err(TemplateField.name),
            ),
          ),
          const SizedBox(height: 12),

          Semantics(
            label: l10n.templatesTypeA11y,
            child: SegmentedButton<TransactionType>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
              segments: [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text(l10n.txTypeExpense),
                  icon: const Icon(Icons.arrow_downward),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text(l10n.txTypeIncome),
                  icon: const Icon(Icons.arrow_upward),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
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
            label: l10n.fieldAmount,
            textInputAction: TextInputAction.next,
            errorText: err(TemplateField.amount),
            onChanged: (_) => _revalidate(),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _payee,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.templatesPayeeLabel,
              helperText: l10n.templatesPayeeHelper,
            ),
          ),
          const SizedBox(height: 12),

          AppDropdown<String>(
            key: ValueKey('account-$_accountId'),
            label: l10n.txFormAccount,
            errorText: err(TemplateField.account),
            value: accounts.any((a) => a.id == _accountId) ? _accountId : null,
            items: [
              for (final a in accounts)
                AppDropdownItem(
                  value: a.id,
                  label: localizedAccountName(a, l10n),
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
            label: l10n.txFormCategory,
            errorText: err(TemplateField.category),
            value: matching.any((c) => c.id == _categoryId)
                ? _categoryId
                : null,
            items: [
              for (final c in matching)
                AppDropdownItem(
                  value: c.id,
                  label: localizedCategoryName(c, l10n),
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
            decoration: InputDecoration(labelText: l10n.templatesNotesLabel),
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
                  child: Text(l10n.actionCancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            semanticsLabel: l10n.actionSaving,
                          ),
                        )
                      : Text(
                          _isEditing
                              ? l10n.templatesSaveChanges
                              : l10n.templatesSaveButton,
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
