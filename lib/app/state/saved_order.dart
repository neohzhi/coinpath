import 'dart:convert';

/// A user-chosen order for a list, stored as a JSON list of ids in app settings.
///
/// Kept separate from the data rows so that reordering never rewrites (or
/// risks) financial records, and needs no database migration.
class SavedOrder {
  SavedOrder._();

  static String encode(Iterable<String> ids) => jsonEncode(ids.toList());

  /// Returns [items] arranged by the [encoded] order.
  ///
  /// Items that are not in the saved order (added since, or restored from a
  /// backup) keep their original relative order and go last. Ids in the saved
  /// order that no longer exist are ignored. Unreadable input leaves [items]
  /// untouched.
  static List<T> apply<T>(
    List<T> items,
    String? encoded,
    String Function(T item) idOf,
  ) {
    if (encoded == null || items.length < 2) return items;

    final Object? decoded;
    try {
      decoded = jsonDecode(encoded);
    } on FormatException {
      return items;
    }
    if (decoded is! List) return items;

    final rank = <String, int>{};
    for (final id in decoded) {
      if (id is String) rank.putIfAbsent(id, () => rank.length);
    }

    final known = items.where((item) => rank.containsKey(idOf(item))).toList()
      ..sort((a, b) => rank[idOf(a)]!.compareTo(rank[idOf(b)]!));
    final unknown = items.where((item) => !rank.containsKey(idOf(item)));
    return [...known, ...unknown];
  }
}
