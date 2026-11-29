import 'package:coinpath/features/transactions/domain/transaction_item.dart';

/// What a tap on a home-screen widget asks the app to do.
///
/// Widgets send plain links (`coinpath://widget/...`). Nothing here touches
/// data: the app decides what to do with an action once it is running and the
/// user has finished onboarding (see `main_scaffold.dart`).
///
///   coinpath://widget/add?type=expense|income|transfer
///   coinpath://widget/template?id=<template id>
///   coinpath://widget/templates
///   coinpath://widget/tab?i=0..4         (0 Home, 1 Activity, 2 Budgets, ...)
sealed class WidgetAction {
  const WidgetAction();

  static const String scheme = 'coinpath';
  static const String host = 'widget';
  static const int tabCount = 5;

  /// Returns `null` for anything that is not a well-formed widget link, so an
  /// unknown or tampered link is simply ignored.
  static WidgetAction? parse(Uri? uri) {
    if (uri == null || uri.scheme != scheme || uri.host != host) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length != 1) return null;

    switch (segments.first) {
      case 'add':
        final type = switch (uri.queryParameters['type']) {
          'expense' => TransactionType.expense,
          'income' => TransactionType.income,
          'transfer' => TransactionType.transfer,
          _ => null,
        };
        return type == null ? null : AddTransactionAction(type);
      case 'template':
        final id = uri.queryParameters['id'];
        return (id == null || id.isEmpty) ? null : LogTemplateAction(id);
      case 'templates':
        return const OpenTemplatesAction();
      case 'tab':
        final i = int.tryParse(uri.queryParameters['i'] ?? '');
        return (i == null || i < 0 || i >= tabCount) ? null : OpenTabAction(i);
    }
    return null;
  }
}

/// Opens the new-transaction form with the type already chosen.
class AddTransactionAction extends WidgetAction {
  const AddTransactionAction(this.type);
  final TransactionType type;
}

/// Logs a saved template right away (with Undo), like the Home screen does.
class LogTemplateAction extends WidgetAction {
  const LogTemplateAction(this.templateId);
  final String templateId;
}

/// Opens the template picker (or the templates screen when there are none).
class OpenTemplatesAction extends WidgetAction {
  const OpenTemplatesAction();
}

/// Switches to a main tab.
class OpenTabAction extends WidgetAction {
  const OpenTabAction(this.tab);
  final int tab;
}
