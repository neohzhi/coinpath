import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';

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
}) {
  final errors = <TemplateField, String>{};

  final name = t.name.trim();
  if (name.isEmpty) {
    errors[TemplateField.name] = 'Give the template a name';
  } else if (name.length > kMaxTemplateNameLength) {
    errors[TemplateField.name] =
        'Keep the name under $kMaxTemplateNameLength characters';
  } else if (existing.any(
    (e) => e.id != t.id && e.name.trim().toLowerCase() == name.toLowerCase(),
  )) {
    errors[TemplateField.name] = 'You already have a template called "$name"';
  }

  if (!t.amount.isFinite || t.amount <= 0) {
    errors[TemplateField.amount] = 'Enter an amount greater than 0';
  } else if (t.amount > kMaxTemplateAmount) {
    errors[TemplateField.amount] = 'That amount is too large';
  }

  if (t.type == TransactionType.transfer) {
    errors[TemplateField.type] = 'Transfers can\'t be saved as templates';
  }

  errors.addAll(templateIssues(t, accounts: accounts, categories: categories));
  return errors;
}

/// Problems that can appear *after* a template was saved, because its account
/// or category was deleted or changed meanwhile. The Templates screen shows
/// these as "Needs attention"; logging such a template is refused.
Map<TemplateField, String> templateIssues(
  TransactionTemplate t, {
  required Iterable<Account> accounts,
  required Iterable<Category> categories,
}) {
  final issues = <TemplateField, String>{};

  if (t.accountId.trim().isEmpty) {
    issues[TemplateField.account] = 'Pick an account';
  } else if (!accounts.any((a) => a.id == t.accountId)) {
    issues[TemplateField.account] =
        'The account for this template was deleted. Pick another.';
  }

  if (t.categoryId.trim().isEmpty) {
    issues[TemplateField.category] = 'Pick a category';
  } else {
    Category? category;
    for (final c in categories) {
      if (c.id == t.categoryId) category = c;
    }
    if (category == null) {
      issues[TemplateField.category] =
          'The category for this template was deleted. Pick another.';
    } else if (t.type != TransactionType.transfer &&
        category.isIncome != (t.type == TransactionType.income)) {
      issues[TemplateField.category] = t.type == TransactionType.income
          ? 'Pick an income category'
          : 'Pick an expense category';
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
String uniqueCopyName(String name, Iterable<TransactionTemplate> existing) {
  final taken = existing.map((e) => e.name.trim().toLowerCase()).toSet();
  final base = name.trim();
  String fit(String suffix) {
    final maxBase = kMaxTemplateNameLength - suffix.length;
    if (maxBase <= 0) {
      return suffix.trimLeft().substring(0, kMaxTemplateNameLength);
    }
    final head = base.length > maxBase
        ? base.substring(0, maxBase).trimRight()
        : base;
    return '$head$suffix';
  }

  var candidate = fit(' copy');
  var n = 2;
  while (taken.contains(candidate.toLowerCase())) {
    candidate = fit(' copy $n');
    n++;
  }
  return candidate;
}
