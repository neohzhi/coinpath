import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_controller.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/features/home_widget/domain/widget_action.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/features/templates/presentation/template_editor_sheet.dart';
import 'package:coinpath/features/templates/presentation/template_selector.dart';
import 'package:coinpath/features/templates/presentation/templates_view.dart';
import 'package:coinpath/features/transactions/presentation/add_edit_transaction_view.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// Carries out a tap that came from a home-screen widget. Called by
/// `MainScaffold`, so it only ever runs once the user is past onboarding and
/// the main screen exists.
///
/// Rules:
///  * add-form links only open the form: nothing is written until the user saves;
///  * templates open via the picker (`OpenTemplatesAction`), and logging a
///    chosen template uses `logTemplate` and always offers Undo;
///  * tab links return to the main screen first (the user asked to see it).
Future<void> runWidgetAction({
  required BuildContext context,
  required WidgetRef ref,
  required WidgetAction action,
  required ValueChanged<int> openTab,
}) async {
  switch (action) {
    case AddTransactionAction(:final type):
      Navigator.of(context).popUntil((route) => route.isFirst);
      unawaited(
        context.pushPage<void>(AddEditTransactionView(initialType: type)),
      );

    case OpenTabAction(:final tab):
      Navigator.of(context).popUntil((route) => route.isFirst);
      openTab(tab);

    case OpenTemplatesAction():
      Navigator.of(context).popUntil((route) => route.isFirst);
      final commands = ref.commands;
      final templates = ref.read(templatesProvider);
      if (templates.isEmpty) {
        unawaited(context.pushPage<void>(const TemplatesView()));
        return;
      }
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => TemplateSelectorSheet(
          onSelected: (tmpl) => _logTemplate(context, commands, tmpl),
        ),
      );
  }
}

Future<void> _logTemplate(
  BuildContext context,
  AppController commands,
  TransactionTemplate tmpl,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final result = await commands.logTemplate(tmpl.id);
  if (result.ok) {
    showUndoSnackBar(
      messenger,
      l10n.homeLoggedTemplate(tmpl.name),
      () => commands.deleteTransaction(result.transaction!.id),
      actionLabel: l10n.actionUndo,
    );
    return;
  }

  showNotice(
    messenger,
    result.error ?? l10n.homeTemplateLogError,
    kind: NoticeKind.error,
    // A template that still exists but is broken can be fixed on the spot.
    actionLabel: l10n.actionFix,
    onAction: () {
      if (context.mounted) showTemplateEditor(context, template: tmpl);
    },
  );
}
