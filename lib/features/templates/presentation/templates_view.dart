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

    return Scaffold(
      appBar: AppBar(title: const Text('Templates')),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Create a new template',
        onPressed: () => showTemplateEditor(context),
        child: const Icon(Icons.add),
      ),
      body: templates.isEmpty
          ? Center(
              child: SingleChildScrollView(
                padding: context.scrollPadding(fab: true),
                child: EmptyState(
                  icon: Icons.flash_on,
                  title: 'No templates yet',
                  subtitle: 'Save the things you log again and again, like coffee or lunch, and add them in one tap.',
                  buttonText: 'Create a template',
                  onButtonPressed: () => showTemplateEditor(context),
                ),
              ),
            )
          : Column(
              children: [
                if (broken > 0) _AttentionBanner(count: broken),
                Expanded(
                  child: LongPressReorderList<TransactionTemplate>(
                    padding: context.scrollPadding(top: 8, fab: true),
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
            Expanded(
              child: Text(
                count == 1
                    ? '1 template needs attention. Its account or category was deleted.'
                    : '$count templates need attention. Their account or category was deleted.',
              ),
            ),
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
            'Logged "${t.name}"',
            () => commands.deleteTransaction(result.transaction!.id),
          );
        } else {
          showNotice(
            messenger,
            result.error ?? 'Could not log this template.',
            kind: NoticeKind.error,
            actionLabel: 'Fix',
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
        error ?? 'Duplicated "${t.name}"',
        kind: error == null ? NoticeKind.success : NoticeKind.error,
      );
    }

    Future<void> remove() async {
      final messenger = ScaffoldMessenger.of(context);
      final ok = await confirmDestructive(
        context,
        title: 'Delete template?',
        message:
            '"${t.name}" will be removed. Transactions you already logged with it are not affected.',
      );
      if (!ok) return;
      await commands.deleteTemplate(t.id);
      showUndoSnackBar(
        messenger,
        'Template deleted',
        () => commands.addTemplate(t),
      );
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 8, 4, 12),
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
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: tint.withAlpha(35),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            hasIssues
                                ? Icons.warning_amber_rounded
                                : AppIcons.resolve(category?.iconCode),
                            color: tint,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.name,
                                maxLines: 1,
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
                              Text(
                                '${account?.name ?? 'No account'} • ${category?.name ?? 'No category'}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                              if (hasIssues)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    'Needs attention: ${issues.values.first}',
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
                tooltip: 'More actions for ${t.name}',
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
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Edit'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'duplicate',
                    child: ListTile(
                      leading: Icon(Icons.copy_outlined),
                      title: Text('Duplicate'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete_outline),
                      title: Text('Delete'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: hasIssues
                ? FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: edit,
                    icon: const Icon(Icons.build_outlined),
                    label: const Text('Fix this template'),
                  )
                : FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: _logging ? null : use,
                    icon: const Icon(Icons.flash_on),
                    label: Text('Log "${t.name}" now'),
                  ),
          ),
        ],
      ),
    );
  }
}
