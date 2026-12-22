import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:coinpath/app/state/app_controller.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/data/ledger_repository.dart';

/// The persistence implementation. Overridden in `main()` (Drift) and in tests
/// (in-memory), so nothing in the app constructs a database by itself.
final ledgerRepositoryProvider = Provider<LedgerRepository>(
  (ref) => throw UnimplementedError(
    'Override ledgerRepositoryProvider in ProviderScope',
  ),
);

/// Data loaded before `runApp`, so the first frame is never a loading screen.
final initialAppDataProvider = Provider<AppData>(
  (ref) => throw UnimplementedError(
    'Override initialAppDataProvider in ProviderScope',
  ),
);

/// Id source. Tests override it with a counter for deterministic ids.
final idGeneratorProvider = Provider<String Function()>((ref) {
  const uuid = Uuid();
  return uuid.v4;
});

/// The single source of truth. State is an immutable [AppData]; commands live
/// on [AppController] (`ref.read(appControllerProvider.notifier)`).
final appControllerProvider = NotifierProvider<AppController, AppData>(
  AppController.new,
);

/// Counts failed saves; the app shell listens and tells the user.
class SaveFailures extends Notifier<int> {
  @override
  int build() => 0;

  void report() => state++;
}

final saveFailureProvider = NotifierProvider<SaveFailures, int>(
  SaveFailures.new,
);

/// Granular, rebuild-friendly slice: widgets that only need the theme mode
/// rebuild only when it changes (add more slices the same way when needed).
final themeModeProvider = Provider(
  (ref) => ref.watch(appControllerProvider.select((d) => d.themeMode)),
);

/// Conveniences for widgets. `watchApp()` subscribes the widget to every change
/// of [AppData] and returns the controller whose getters read the latest state
/// (this keeps the existing screens' `state.accounts` / `state.addX()` calls).
extension AppWidgetRef on WidgetRef {
  AppController watchApp() {
    watch(appControllerProvider);
    return read(appControllerProvider.notifier);
  }

  AppController readApp() => read(appControllerProvider.notifier);
}
