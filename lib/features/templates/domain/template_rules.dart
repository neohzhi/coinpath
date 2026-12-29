import 'dart:ui' show Locale;

import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// The fields a template editor can show an error on.
enum TemplateField { name, amount, type, account, category }

/// Largest amount accepted (keeps SQLite integers and the UI sane).
const double kMaxTemplateAmount = 1e12;
const int kMaxTemplateNameLength = 40;

/// Pure validation shared by the editor (inline errors) and the controller
/// (the authoritative gate), so the two can never disagree.
///
/// Returns one message per invalid field; empty means valid.
Map<TemplateField, String> validateTemplate(
  TransactionTemplate t, {
  required Iterable<TransactionTemplate> existing,
  required Iterable<Account> accounts,
  required Iterable<Category> categories,
  AppLocalizations? l10n,
}) {
  final loc = l10n ?? lookupSafeAppLocalizations(const Locale('en'));
  final errors = <TemplateField, String>{};

  final name = t.name.trim();
  if (name.isEmpty) {
    errors[TemplateField.name] = loc.templateErrNameEmpty;
  } else if (name.length > kMaxTemplateNameLength) {
    errors[TemplateField.name] = loc.templateErrNameTooLong(
      kMaxTemplateNameLength,
    );
  } else if (existing.any(
    (e) => e.id != t.id && e.name.trim().toLowerCase() == name.toLowerCase(),
  )) {
    errors[TemplateField.name] = loc.templateErrNameDuplicate(name);
  }

  if (!t.amount.isFinite || t.amount <= 0) {
    errors[TemplateField.amount] = loc.errAmountGtZero;
  } else if (t.amount > kMaxTemplateAmount) {
    errors[TemplateField.amount] = loc.templateErrAmountTooLarge;
  }

  if (t.type == TransactionType.transfer) {
    errors[TemplateField.type] = loc.templateErrNoTransfer;
  }

  errors.addAll(
    templateIssues(t, accounts: accounts, categories: categories, l10n: loc),
  );
  return errors;
}

/// Problems that can appear *after* a template was saved, because its account
/// or category was deleted or changed meanwhile. The Templates screen shows
/// these as "Needs attention"; logging such a template is refused.
Map<TemplateField, String> templateIssues(
  TransactionTemplate t, {
  required Iterable<Account> accounts,
  required Iterable<Category> categories,
  AppLocalizations? l10n,
}) {
  final loc = l10n ?? lookupSafeAppLocalizations(const Locale('en'));
  final issues = <TemplateField, String>{};

  if (t.accountId.trim().isEmpty) {
    issues[TemplateField.account] = loc.templateIssuePickAccount;
  } else if (!accounts.any((a) => a.id == t.accountId)) {
    issues[TemplateField.account] = loc.templateIssueAccountDeleted;
  }

  if (t.categoryId.trim().isEmpty) {
    issues[TemplateField.category] = loc.templateIssuePickCategory;
  } else {
    Category? category;
    for (final c in categories) {
      if (c.id == t.categoryId) category = c;
    }
    if (category == null) {
      issues[TemplateField.category] = loc.templateIssueCategoryDeleted;
    } else if (t.type != TransactionType.transfer &&
        category.isIncome != (t.type == TransactionType.income)) {
      issues[TemplateField.category] = t.type == TransactionType.income
          ? loc.templateIssuePickIncomeCategory
          : loc.templateIssuePickExpenseCategory;
    }
  }
  return issues;
}

/// Stable sort by [TransactionTemplate.sortOrder]. (`List.sort` is not stable,
/// and templates saved before ordering existed all have sortOrder 0.)
List<TransactionTemplate> sortTemplates(
  Iterable<TransactionTemplate> templates,
) {
  final indexed = templates.toList().asMap().entries.toList()
    ..sort((a, b) {
      final c = a.value.sortOrder.compareTo(b.value.sortOrder);
      return c != 0 ? c : a.key.compareTo(b.key);
    });
  return [for (final e in indexed) e.value];
}

/// "Coffee" -> "Coffee copy" -> "Coffee copy 2" ... never colliding, even
/// when [name] is near [kMaxTemplateNameLength].
String uniqueCopyName(
  String name,
  Iterable<TransactionTemplate> existing, {
  AppLocalizations? l10n,
}) {
  final loc = l10n ?? lookupSafeAppLocalizations(const Locale('en'));
  final taken = existing.map((e) => e.name.trim().toLowerCase()).toSet();
  final base = name.trim();
  String fit(String Function(String) format) {
    final overhead = format('').length;
    final maxBase = kMaxTemplateNameLength - overhead;
    if (maxBase <= 0) {
      final raw = format('').trim();
      return raw.length <= kMaxTemplateNameLength
          ? raw
          : raw.substring(0, kMaxTemplateNameLength);
    }
    final head = base.length > maxBase
        ? base.substring(0, maxBase).trimRight()
        : base;
    return format(head);
  }

  var candidate = fit((b) => loc.templateCopySuffix(b));
  var n = 2;
  while (taken.contains(candidate.toLowerCase())) {
    candidate = fit((b) => loc.templateCopySuffixNumbered(b, n));
    n++;
  }
  return candidate;
}
