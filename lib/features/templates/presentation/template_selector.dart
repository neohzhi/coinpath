import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/features/templates/domain/template_rules.dart';
import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/presentation/template_editor_sheet.dart';
import 'package:coinpath/features/templates/presentation/templates_view.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Quick picker shown from the Home screen and the transaction form.
class TemplateSelectorSheet extends ConsumerWidget {
  final ValueChanged<TransactionTemplate> onSelected;

  const TemplateSelectorSheet({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final templates = ref.watch(templatesProvider);
    final money = ref.watch(moneyProvider);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        20,
        16,
        20,
        context.sheetBottomPadding(),
      ),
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
                    l10n.templatesTitle,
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
                label: Text(l10n.actionManage),
              ),
              IconButton(
                tooltip: l10n.actionClose,
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (templates.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Text(l10n.templatesSelectorEmpty)),
            )
          else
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
                  final category = categories.byId(tmpl.categoryId);
                  final tint = broken
                      ? context.warningColor
                      : (category != null
                            ? Color(category.colorValue)
                            : theme.colorScheme.primary);
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadii.mdBorder,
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
                      backgroundColor: tint.withAlpha(35),
                      child: Icon(
                        broken
                            ? Icons.warning_amber_rounded
                            : AppIcons.resolve(category?.iconCode),
                        color: AppColors.iconOnTint(
                          tint,
                          isDark: theme.brightness == Brightness.dark,
                        ),
                      ),
                    ),
                    title: Text(
                      tmpl.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: broken
                        ? Text(l10n.templatesSelectorBroken)
                        : Semantics(
                            label: money.hidden
                                ? l10n.templatesSelectorHiddenA11y(tmpl.title)
                                : null,
                            excludeSemantics: money.hidden,
                            child: Wrap(
                              spacing: 10,
                              runSpacing: 2,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(tmpl.title),
                                CurrencyText(
                                  amount: tmpl.amount,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: tmpl.type == TransactionType.income
                                        ? context.incomeColor
                                        : context.expenseColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                    trailing: theme.platform == TargetPlatform.iOS
                        ? const Icon(Icons.arrow_forward_ios, size: 14)
                        : const Icon(Icons.chevron_right),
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
