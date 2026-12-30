# Source-Code/ (PackSmart)

The PackSmart Flutter application (`packsmart`, Android ID `com.packsmart.app`, targets: `android`, `web`). All `flutter` commands run from this folder.

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
flutter run                  # Android device / emulator
flutter build web
flutter build apk --release
```

## Architecture
- `lib/core/` — constants, enums, seed catalog & smart rule definitions, offline packing guide.
- `lib/models/` — immutable domain models with JSON serialization (`Trip`, `PackingItem`, `LuggageBag`, `PackingTemplate`, `DepartureTask`, `AppSettings`, `BackupPayload`).
- `lib/services/` — `StorageService` (with `SharedPreferencesStorageService` and `InMemoryStorageService`), versioned repositories, `PackingRuleEngine`, `BackupService`.
- `lib/providers/` — `ChangeNotifier` state providers (`TripsProvider`, `TemplatesProvider`, `SettingsProvider`, `PackSmartController`).
- `lib/theme/` — Material 3 light & dark themes.
- `lib/utils/` — offline ID generator, date/weight formatters.
- `lib/widgets/` — reusable cards, animated progress ring, item editor sheet.
- `lib/screens/` — Home, Trips, Trip Wizard, Trip Detail (Checklist / Bags / Departure & Notes), Templates, Backup & Restore, Settings, Guide.
