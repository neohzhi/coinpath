import 'package:coinpath/data/backup_codec.dart';

/// What a backup file contains, shown to the user BEFORE anything is replaced.
/// Pure Dart (no Flutter), so it is unit-tested directly.
class RestorePreview {
  const RestorePreview({required this.result, required this.current});

  /// The fully validated file.
  final BackupParseResult result;

  /// Record counts of the data currently in the app.
  final Map<String, int> current;

  BackupData get data => result.data;
  List<String> get warnings => result.warnings;

  Map<String, int> get incoming => result.data.counts;

  /// Plain-language text for the confirmation dialog.
  String summary() {
    final b = StringBuffer();
    final when = result.exportedAt;
    b.writeln(
      when == null
          ? 'This backup contains:'
          : 'This backup, made ${_stamp(when)}, contains:',
    );
    b.writeln(_describe(incoming));
    b.writeln();
    b.writeln('It will REPLACE your current data:');
    b.writeln(_describe(current));
    if (result.carriedOver.isNotEmpty) {
      b.writeln();
      b.writeln(
        'This older backup has no ${result.carriedOver.map(BackupCodec.labelOf).join(' or ')}, '
        'so yours are kept.',
      );
    }
    b.writeln();
    b.write(
      'Your current data is saved first, so you can undo this from Settings.',
    );
    return b.toString();
  }

  static String _stamp(DateTime d) =>
      '${d.year}-${_two(d.month)}-${_two(d.day)} ${_two(d.hour)}:${_two(d.minute)}';

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _describe(Map<String, int> counts) {
    final parts = [
      for (final e in counts.entries)
        if (e.value > 0)
          '${e.value} ${e.value == 1 ? _singular(e.key) : BackupCodec.labelOf(e.key)}',
    ];
    return parts.isEmpty ? 'nothing' : parts.join(', ');
  }

  static String _singular(String key) => switch (key) {
    'accounts' => 'account',
    'categories' => 'category',
    'transactions' => 'transaction',
    'budgets' => 'budget',
    'goals' => 'goal',
    'subscriptions' => 'subscription',
    'loans' => 'loan',
    'billSplits' => 'bill split',
    'assets' => 'asset',
    'templates' => 'template',
    _ => key,
  };
}

/// Result of reading a backup file: either a preview, or a user-facing error.
class RestorePrep {
  const RestorePrep.ok(RestorePreview this.preview) : error = null;
  const RestorePrep.error(String this.error) : preview = null;

  final RestorePreview? preview;
  final String? error;
}
