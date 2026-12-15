# Coinpath iOS widgets (Xcode steps)

Android needs no manual steps. iOS widgets live in a separate **Widget Extension target**, which
cannot be created by editing files, so this folder holds the Swift source and two entitlement files.
It is **not compiled or tested** (no Xcode was available when it was written).

What you get (same design and data as Android):

| Widget | Sizes | Notes |
|---|---|---|
| Quick Add | medium, large | Expense / Income / Transfer / Templates (opens the template picker), as a 2 x 2 grid (same as Android from a 4 x 2 up) |
| Overview | small, medium, large | "+ Expense" button (medium/large), Net + next bill (large) |
| Budgets | small (one budget as a card), medium, large | worst budget first, as many rows as fit (about 2 medium, 6 large), Over / Near limit chips |

The widget gallery shows generic sample data; your real figures only appear on placed widgets.
Widgets follow the phone's light/dark setting (like the Android widgets), not the app's own Theme setting.

## Steps
1. `flutter pub get`, then open `ios/Runner.xcworkspace` in Xcode.
2. **File > New > Target > Widget Extension.** Name: `CoinpathWidgets`.
   Untick "Include Live Activity" and "Include Configuration App Intent". Let Xcode embed it in Runner.
   Set the extension's iOS Deployment Target to 15.0 (same as Runner).
3. Delete the Swift files Xcode generated, then drag in `CoinpathWidgets.swift` from this folder
   (target membership: `CoinpathWidgets` only).
4. **Signing & Capabilities** for BOTH `Runner` and `CoinpathWidgets`:
   pick your Team, then **+ Capability > App Groups** and add `group.com.coinpath.app`.
   (`Runner.entitlements` and `CoinpathWidgets.entitlements` here show the expected contents.)
   If you use another group id, change it in `CoinpathWidgets.swift` AND `PluginHomeWidgetGateway.appGroupId`.
5. The extension's bundle id must be the Runner id plus a suffix: `com.coinpath.app.CoinpathWidgets`.
6. In `lib/features/home_widget/data/home_widget_gateway.dart`, set `kIosWidgetExtensionBuilt = true`. Until then the app
   does not send widget data on iOS and hides Settings > Home Screen Widgets, because there is no widget to update.
7. Build and run Runner once (the app writes the widget data), then add the widgets from the home screen.

`Info.plist` already registers the `coinpath://` scheme and turns off Flutter's automatic deep-link
routing, so widget taps are handled by the app (`HomeWidgetHost`).

## iOS behaviour worth knowing
- iOS decides when widgets refresh. The app asks for a refresh on every data change, and the widget
  also re-renders shortly after midnight, but iOS may delay either.
- Small widgets can only open the app (one tap target); the buttons on Overview and Quick Add work in
  medium and large.
- Tapping a template button opens the app and logs it with Undo, same as Android.
- App Groups need a development team set in Xcode. If Xcode refuses the capability with a free Apple ID,
  a paid Apple Developer account is required to run the widgets on a real device.
