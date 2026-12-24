import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The wall clock. Tests override it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The current calendar day. Anything showing "this month", a budget period or
/// "days left" watches it, so the screen moves on when the date does.
final todayProvider = NotifierProvider<Today, DateTime>(Today.new);

class Today extends Notifier<DateTime> {
  @override
  DateTime build() => _read();

  DateTime _read() {
    final now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  /// Notifies only when the day actually changed.
  void refresh() => state = _read();
}

/// Keeps [todayProvider] current: at midnight while the app is open, and on
/// resume (a suspended app's timers cannot be relied on).
class DayWatcher extends ConsumerStatefulWidget {
  const DayWatcher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DayWatcher> createState() => _DayWatcherState();
}

class _DayWatcherState extends ConsumerState<DayWatcher>
    with WidgetsBindingObserver {
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _schedule();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnight?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() {
    ref.read(todayProvider.notifier).refresh();
    _schedule();
  }

  void _schedule() {
    _midnight?.cancel();
    final now = ref.read(clockProvider)();
    final next = DateTime(now.year, now.month, now.day + 1);
    final delay = next.difference(now);
    const minDelay = Duration(milliseconds: 200);
    _midnight = Timer(delay < minDelay ? minDelay : delay, _refresh);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
