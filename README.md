# StockMate — Free Offline Inventory Manager

StockMate is a Flutter Android app for small shops, side hustles, market stalls, and home businesses. It is entirely free: no ads, subscriptions, paid tiers, paywalls, or in-app purchases.

## Features

- Dashboard with product count, inventory value, low-stock alerts, and recent sales.
- Create, edit, search, filter, and delete products.
- Track SKU, category, selling price, cost price, quantity, and low-stock threshold.
- Record sales and automatically reduce stock.
- Prevent sales when the requested quantity exceeds available stock.
- Sales history with totals and timestamps.
- Local persistence using `shared_preferences`; no account or internet connection required.
- Responsive Material 3 UI with a light/dark theme toggle.
- Sample inventory data can be loaded from Settings to explore the app.

## Run in VS Code

1. Install the Flutter SDK and Android SDK, then install the Flutter and Dart VS Code extensions.
2. Extract this ZIP and open the `StockMate` folder in VS Code.
3. Open Terminal → New Terminal and run:

   ```bash
   flutter doctor
   flutter pub get
   flutter devices
   flutter run
   ```

4. Choose your Android emulator (for example, `emulator-5554`) when prompted.

If Flutter says the Android device is found but unsupported by the project, run `flutter create .` from the project root, select Android when prompted if needed, then run `flutter pub get` and `flutter run`. This regenerates platform scaffolding while preserving the Dart source.

## Build an Android APK

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

The APK is normally created at `build/app/outputs/flutter-apk/app-release.apk`.

## Data and privacy

All product, sale, and theme data is stored locally on the device. Uninstalling the app or clearing its storage may delete this data. There is no backend, telemetry, analytics, ad SDK, or login.

## Important notes

- Inventory value is calculated from **cost price × quantity**.
- Estimated sales revenue is calculated from recorded sale line items.
- This is a practical starter product, not accounting or tax software. Verify your own business records and back up important information.
- The app has been checked for project structure and source consistency in this generated package. Run `flutter analyze`, `flutter test`, and an Android build on a machine with Flutter installed before distributing it.
