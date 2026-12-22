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

/// Carries out a tap that came from a home-screen widget. Called by
/// `MainScaffold`, so it only ever runs once the user is past onboarding and
/// the main screen exists.
///
/// Rules:
///  * add-form links only open the form: nothing is written until the user saves;
///  * a template link logs through the same `logTemplate` the Home screen uses
///    and always offers Undo;
///  * tab links return to the main screen first (the user asked to see it).
Future<void> runWidgetAction({
  required BuildContext context,
  required WidgetRef ref,
  required WidgetAction action,
  required ValueChanged<int> openTab,
}) async {
  switch (action) {
    case AddTransactionAction(:final type):
      context.pushPage(AddEditTransactionView(initialType: type));

    case OpenTabAction(:final tab):
      Navigator.of(context).popUntil((route) => route.isFirst);
      openTab(tab);

    case OpenTemplatesAction():
      final commands = ref.commands;
      final templates = ref.read(templatesProvider);
      if (templates.isEmpty) {
        context.pushPage(const TemplatesView());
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
          templates: templates,
          onSelected: (tmpl) => _logTemplate(context, commands, tmpl),
        ),
      );

    case LogTemplateAction(:final templateId):
      final matches = ref
          .read(templatesProvider)
          .where((t) => t.id == templateId);
      await _logTemplate(
        context,
        ref.commands,
        matches.isEmpty ? null : matches.first,
        id: templateId,
      );
  }
}

Future<void> _logTemplate(
  BuildContext context,
  AppController commands,
  TransactionTemplate? tmpl, {
  String? id,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final result = await commands.logTemplate(id ?? tmpl!.id);
  if (result.ok) {
    showUndoSnackBar(
      messenger,
      'Logged "${tmpl?.name ?? 'template'}"',
      () => commands.deleteTransaction(result.transaction!.id),
    );
    return;
  }

  showNotice(
    messenger,
    result.error ?? 'Could not log this template.',
    kind: NoticeKind.error,
    // A template that still exists but is broken can be fixed on the spot.
    actionLabel: tmpl == null ? null : 'Fix',
    onAction: tmpl == null
        ? null
        : () {
            if (context.mounted) showTemplateEditor(context, template: tmpl);
          },
  );
}
