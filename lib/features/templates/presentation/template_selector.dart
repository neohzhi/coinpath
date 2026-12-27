import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/features/templates/domain/template_rules.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/features/templates/presentation/template_editor_sheet.dart';
import 'package:coinpath/features/templates/presentation/templates_view.dart';

/// Quick picker shown from the Home screen and the transaction form.
class TemplateSelectorSheet extends ConsumerWidget {
  final ValueChanged<TransactionTemplate> onSelected;

  const TemplateSelectorSheet({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final templates = ref.watch(templatesProvider);
    final money = ref.watch(moneyProvider);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, context.sheetBottomPadding()),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Templates',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  final navigator = Navigator.of(context);
                  navigator.pop();
                  navigator.push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TemplatesView(),
                    ),
                  );
                },
                icon: const Icon(Icons.tune),
                label: const Text('Manage'),
              ),
              IconButton(
                tooltip: 'Close',
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (templates.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Text('No templates saved yet.')),
            )
          else
            // Flexible + scrolling: a long list scrolls instead of overflowing the sheet.
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: templates.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final tmpl = templates[index];
                  final broken = templateIssues(
                    tmpl,
                    accounts: accounts,
                    categories: categories,
                  ).isNotEmpty;
                  // Same icon and colour as the template's category (food,
                  // transport, ...), like the Templates screen.
                  final category = categories.byId(tmpl.categoryId);
                  final tint = broken
                      ? context.warningColor
                      : (category != null
                            ? Color(category.colorValue)
                            : theme.colorScheme.primary);
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: broken
                            ? context.warningColor.withAlpha(150)
                            : AppColors.cardBorder(
                                theme.brightness == Brightness.dark,
                              ),
                      ),
                    ),
                    tileColor: theme.cardTheme.color,
                    leading: CircleAvatar(
                      backgroundColor: tint.withAlpha(30),
                      child: Icon(
                        broken
                            ? Icons.warning_amber_rounded
                            : AppIcons.resolve(category?.iconCode),
                        color: tint,
                      ),
                    ),
                    title: Text(
                      tmpl.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      broken
                          ? 'Needs attention. Open Manage to fix it.'
                          : '${tmpl.title} • ${money.format(tmpl.amount)}',
                      semanticsLabel: (!broken && money.hidden)
                          ? '${tmpl.title}, amount hidden'
                          : null,
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: () {
                      if (broken) {
                        showTemplateEditor(context, template: tmpl);
                        return;
                      }
                      onSelected(tmpl);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
