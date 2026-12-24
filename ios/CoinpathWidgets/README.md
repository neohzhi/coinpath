# Coinpath iOS widgets

The `CoinpathWidgetsExtension` target is already in `ios/Runner.xcodeproj` and embedded in Runner.
Same JSON contract and deep links as the Android widgets (`coinpath://widget/...`, handled by `HomeWidgetHost`).

| Widget | Sizes |
|---|---|
| Quick Add | medium, large (iOS has no 4 x 1 size) |
| Overview | small, medium, large |
| Budgets | small (one budget), medium, large |

Widgets follow the phone's light/dark setting, not the app's own Theme setting. The gallery shows sample data.

## Before the first device build
1. In Apple Developer > Identifiers, add the App Group `group.com.coinpath.app` and enable it on both App IDs:
   `com.coinpath.app` and `com.coinpath.app.CoinpathWidgets`.
2. Xcode > Runner.xcworkspace > Signing & Capabilities: pick your Team for both targets `Runner` and
   `CoinpathWidgetsExtension` (the App Groups capability is already in their `.entitlements` files).
   A free Apple ID cannot use App Groups; the widgets then cannot run on a real device.
3. If you use another group id, change it in `CoinpathWidgets.swift` AND `PluginHomeWidgetGateway.appGroupId`.

## Check on a device
1. Run Runner once so the app writes the widget data, then add the widgets: touch and hold the home screen > + > Coinpath.
2. Tap each button: Expense, Income, Transfer open the add screen, Templates opens the picker, Overview opens Home, Budgets opens Budgets.
3. Switch the phone to dark mode and turn on privacy mode in the app: amounts show as hidden.

## Notes
- The extension's version comes from the app's (`FLUTTER_BUILD_NAME` / `FLUTTER_BUILD_NUMBER`), as App Store upload requires.
- iOS decides when widgets refresh. The app asks for a refresh on every data change and the widget re-renders shortly after midnight.
- Small widgets have one tap target, so the buttons only work in medium and large.
- `.github/workflows/ios-build-check.yml` compiles the app and the extension on macOS without signing.
