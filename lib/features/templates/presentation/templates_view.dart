import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/features/templates/domain/template_rules.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/widgets/empty_state.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/features/templates/presentation/template_editor_sheet.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/widgets/long_press_reorder_list.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Where users create, edit, reorder (press and hold, then drag), duplicate, delete and use templates.
class TemplatesView extends ConsumerWidget {
  const TemplatesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commands = ref.commands;
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final templates = ref.watch(templatesProvider);
    final broken = templates
        .where(
          (t) => templateIssues(
            t,
            accounts: accounts,
            categories: categories,
          ).isNotEmpty,
        )
        .length;

    final l10n = context.l10n;
    final isCupertino = Theme.of(context).platform == TargetPlatform.iOS;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.templatesTitle),
        actions: [
          if (isCupertino)
            IconButton(
              tooltip: l10n.templatesAddTooltip,
              icon: const Icon(Icons.add),
              onPressed: () => showTemplateEditor(context),
            ),
        ],
      ),
      floatingActionButton: isCupertino
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: l10n.templatesAddTooltip,
              onPressed: () => showTemplateEditor(context),
              child: const Icon(Icons.add),
            ),
      body: templates.isEmpty
          ? Center(
              child: SingleChildScrollView(
                padding: context.scrollPadding(fab: !isCupertino),
                child: EmptyState(
                  icon: Icons.flash_on,
                  title: l10n.templatesEmptyTitle,
                  subtitle: l10n.templatesEmptySubtitle,
                  buttonText: l10n.templatesCreate,
                  onButtonPressed: () => showTemplateEditor(context),
                ),
              ),
            )
          : Column(
              children: [
                if (broken > 0) _AttentionBanner(count: broken),
                Expanded(
                  child: LongPressReorderList<TransactionTemplate>(
                    padding: context.scrollPadding(top: 8, fab: !isCupertino),
                    spacing: 10,
                    cornerRadius: 16,
                    items: templates,
                    idOf: (t) => t.id,
                    onReorder: commands.reorderTemplates,
                    itemBuilder: (context, t) => _TemplateCard(template: t),
                  ),
                ),
              ],
            ),
    );
  }
}

class _AttentionBanner extends StatelessWidget {
  const _AttentionBanner({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = context.warningColor;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withAlpha(28),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(120)),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: color),
            const SizedBox(width: 10),
            Expanded(child: Text(context.l10n.templatesAttentionBanner(count))),
          ],
        ),
      ),
    );
  }
}

class _TemplateCard extends ConsumerStatefulWidget {
  const _TemplateCard({required this.template});

  final TransactionTemplate template;

  @override
  ConsumerState<_TemplateCard> createState() => _TemplateCardState();
}

class _TemplateCardState extends ConsumerState<_TemplateCard> {
  bool _logging = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final commands = ref.commands;
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final theme = Theme.of(context);
    final t = widget.template;

    final account = accounts.byId(t.accountId);
    final category = categories.byId(t.categoryId);
    final issues = templateIssues(
      t,
      accounts: accounts,
      categories: categories,
      l10n: l10n,
    );
    final hasIssues = issues.isNotEmpty;
    final tint = hasIssues
        ? context.warningColor
        : (category != null
              ? Color(category.colorValue)
              : theme.colorScheme.primary);
    final isIncome = t.type == TransactionType.income;
    final amountColor = isIncome ? context.incomeColor : context.expenseColor;

    Future<void> edit() => showTemplateEditor(context, template: t);

    Future<void> use() async {
      if (_logging) return;
      final messenger = ScaffoldMessenger.of(context);
      setState(() => _logging = true);
      try {
        final result = await commands.logTemplate(t.id);
        if (result.ok) {
          showUndoSnackBar(
            messenger,
            l10n.homeLoggedTemplate(t.name),
            () => commands.deleteTransaction(result.transaction!.id),
            actionLabel: l10n.actionUndo,
          );
        } else {
          showNotice(
            messenger,
            result.error ?? l10n.homeTemplateLogError,
            kind: NoticeKind.error,
            actionLabel: l10n.actionFix,
            onAction: () {
              if (mounted) edit();
            },
          );
        }
      } finally {
        if (mounted) setState(() => _logging = false);
      }
    }

    Future<void> duplicate() async {
      final messenger = ScaffoldMessenger.of(context);
      final error = await commands.duplicateTemplate(t.id);
      showNotice(
        messenger,
        error ?? l10n.templatesDuplicated(t.name),
        kind: error == null ? NoticeKind.success : NoticeKind.error,
      );
    }

    Future<void> remove() async {
      final messenger = ScaffoldMessenger.of(context);
      final ok = await confirmDestructive(
        context,
        title: l10n.templatesDeleteTitle,
        message: l10n.templatesDeleteMessage(t.name),
        confirmLabel: l10n.actionDelete,
      );
      if (!ok) return;
      final saved = await commands.deleteTemplate(t.id);
      if (!saved) return;
      showUndoSnackBar(
        messenger,
        l10n.templatesDeleted,
        () => commands.addTemplate(t),
        actionLabel: l10n.actionUndo,
      );
    }

    final accLabel = account == null
        ? l10n.templatesNoAccount
        : localizedAccountName(account, l10n);
    final catLabel = category == null
        ? l10n.templatesNoCategory
        : localizedCategoryName(category, l10n);

    return AppCard(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 4, 12),
      radius: 16,
      borderColor: hasIssues ? context.warningColor.withAlpha(150) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: edit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: tint.withAlpha(35),
                          child: Icon(
                            hasIssues
                                ? Icons.warning_amber_rounded
                                : AppIcons.resolve(category?.iconCode),
                            color: AppColors.iconOnTint(
                              tint,
                              isDark: theme.brightness == Brightness.dark,
                            ),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              CurrencyText(
                                amount: t.amount,
                                showSign: true,
                                isIncome: isIncome,
                                isExpense: !isIncome,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: amountColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Wrap(
                                spacing: 10,
                                runSpacing: 2,
                                children: [
                                  Text(
                                    accLabel,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    catLabel,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              if (hasIssues)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    l10n.templatesNeedsAttentionPrefix(
                                      issues.values.first,
                                    ),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: context.warningColor,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: l10n.templatesMoreActions(t.name),
                onSelected: (v) {
                  switch (v) {
                    case 'edit':
                      edit();
                    case 'duplicate':
                      duplicate();
                    case 'delete':
                      remove();
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        const Icon(Icons.edit_outlined, size: 20),
                        const SizedBox(width: 12),
                        Expanded(child: Text(l10n.actionEdit)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'duplicate',
                    child: Row(
                      children: [
                        const Icon(Icons.copy_outlined, size: 20),
                        const SizedBox(width: 12),
                        Expanded(child: Text(l10n.actionDuplicate)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        const Icon(Icons.delete_outline, size: 20),
                        const SizedBox(width: 12),
                        Expanded(child: Text(l10n.actionDelete)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 10),
            child: hasIssues
                ? FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: edit,
                    icon: const Icon(Icons.build_outlined),
                    label: Text(l10n.templatesFixButton),
                  )
                : FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: _logging ? null : use,
                    icon: const Icon(Icons.flash_on),
                    label: Text(l10n.templatesLogNow(t.name)),
                  ),
          ),
        ],
      ),
    );
  }
}
