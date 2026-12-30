# PackSmart

Offline-first travel packing planner built with Flutter and Dart inside the `Common-Template` repository structure.

## Features
- **100% offline & private**: All trips, items, bags, notes, templates, and preferences stay saved locally via versioned JSON storage (`shared_preferences`). No account, cloud sync, or internet connection required.
- **Smart packing rule engine**: Auto-generates tailored packing lists from 10 categories and 138 built-in items based on trip type, climate, transport mode, duration (with configurable laundry cycle cap), travelers, and activities.
- **Multi-step Trip Wizard & Templates**: Create trips from scratch or clone 6 built-in starter templates (Weekend Getaway, Business Trip, Beach Holiday, Mountain Hike & Camp, International Flight, Family Road Trip), plus save any trip as a reusable custom template.
- **Interactive checklist**: Category/bag grouping, collapsible sections, search, filter chips (`All`, `Unpacked`, `Packed`, `Essentials`), sorting, quick-add bar, quantity steppers, bulk pack/uncheck, undo snackbars, and optional haptics.
- **Bags & weight budgeting**: Track Carry-On, Checked, Personal Item, and Daypack weight limits in Metric (`g / kg`) or Imperial (`oz / lb`) with over-limit warnings.
- **Pre-departure tasks & notes**: Per-trip departure checklist and offline booking/travel notes.
- **Offline backup & restore**: Copy/paste versioned JSON backup (Merge or Replace with validation) plus plain-text checklist copy.
- **Offline packing guide & Material 3 themes**: Light, dark, and system themes.

## Repository Layout
- `Source-Code/` — Flutter application (`packsmart`, `com.packsmart.app`, Android + Web).
- `apk/` — Release APKs copied after `flutter build apk --release`.
- `assets/screenshots/` — Documentation screenshots.
- `setup/` — Preserved template scaffolding and commit workflow instructions.

## Common Commands
```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
flutter build web
flutter build apk --release
```
