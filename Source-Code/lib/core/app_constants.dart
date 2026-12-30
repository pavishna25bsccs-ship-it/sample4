import 'package:material_ui/material_ui.dart';

abstract final class AppConstants {
  static const String appName = 'PackSmart';
  static const String appTagline = 'Offline travel packing planner';
  static const String appVersion = '1.0.0';
  static const int storageSchemaVersion = 1;

  static const String storageKeyTrips = 'packsmart_trips_v1';
  static const String storageKeyTemplates = 'packsmart_templates_v1';
  static const String storageKeySettings = 'packsmart_settings_v1';

  static const int defaultLaundryCycleDays = 7;
  static const int minLaundryCycleDays = 3;
  static const int maxLaundryCycleDays = 14;
  static const int maxTravelers = 20;
  static const int maxTripDays = 365;
}

enum TripType {
  leisure('Leisure', Icons.luggage_outlined, Color(0xFF0F766E)),
  business('Business', Icons.business_center_outlined, Color(0xFF1D4ED8)),
  beach('Beach', Icons.beach_access_outlined, Color(0xFF0284C7)),
  hiking('Hiking & Camping', Icons.terrain_outlined, Color(0xFF15803D)),
  cityBreak('City Break', Icons.location_city_outlined, Color(0xFF7C3AED)),
  family('Family', Icons.family_restroom_outlined, Color(0xFFEA580C)),
  international('International', Icons.flight_takeoff_outlined, Color(0xFFBE123C)),
  cruise('Cruise', Icons.directions_boat_outlined, Color(0xFF0369A1));

  const TripType(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  static TripType fromName(String? value) =>
      TripType.values.firstWhere((e) => e.name == value, orElse: () => TripType.leisure);
}

enum ClimateType {
  mild('Mild', Icons.wb_cloudy_outlined, '15–24°C · Light layers'),
  warm('Warm', Icons.wb_sunny_outlined, '25–32°C · Breathable'),
  tropical('Tropical', Icons.water_drop_outlined, 'Hot & humid'),
  cold('Cold', Icons.ac_unit_outlined, 'Below 10°C · Warm gear'),
  rainy('Rainy', Icons.umbrella_outlined, 'Wet weather prep'),
  mixed('Mixed', Icons.thermostat_outlined, 'Variable temperatures');

  const ClimateType(this.label, this.icon, this.hint);
  final String label;
  final IconData icon;
  final String hint;

  static ClimateType fromName(String? value) =>
      ClimateType.values.firstWhere((e) => e.name == value, orElse: () => ClimateType.mild);
}

enum TransportMode {
  flight('Flight', Icons.flight_outlined),
  train('Train', Icons.train_outlined),
  roadTrip('Road Trip', Icons.directions_car_outlined),
  bus('Bus', Icons.directions_bus_outlined),
  cruise('Cruise', Icons.directions_boat_outlined);

  const TransportMode(this.label, this.icon);
  final String label;
  final IconData icon;

  static TransportMode fromName(String? value) =>
      TransportMode.values.firstWhere((e) => e.name == value, orElse: () => TransportMode.flight);
}

enum ActivityType {
  swimming('Swimming', Icons.pool_outlined),
  gym('Gym / Workout', Icons.fitness_center_outlined),
  formal('Formal Event', Icons.checkroom_outlined),
  photography('Photography', Icons.photo_camera_outlined),
  workRemote('Remote Work', Icons.laptop_mac_outlined),
  winterSports('Winter Sports', Icons.downhill_skiing_outlined),
  baby('Traveling with Baby', Icons.child_friendly_outlined),
  camping('Overnight Camp', Icons.forest_outlined);

  const ActivityType(this.label, this.icon);
  final String label;
  final IconData icon;

  static ActivityType? tryFromName(String? value) {
    for (final activity in ActivityType.values) {
      if (activity.name == value) return activity;
    }
    return null;
  }
}

enum BagType {
  carryOn('Carry-On', Icons.work_outline, 7000),
  checked('Checked Bag', Icons.luggage_outlined, 23000),
  personal('Personal Item', Icons.backpack_outlined, 4000),
  daypack('Daypack', Icons.hiking_outlined, 5000);

  const BagType(this.label, this.icon, this.defaultLimitGrams);
  final String label;
  final IconData icon;
  final int defaultLimitGrams;

  static BagType fromName(String? value) =>
      BagType.values.firstWhere((e) => e.name == value, orElse: () => BagType.carryOn);
}

enum WeightUnit {
  metric('Metric (g / kg)'),
  imperial('Imperial (oz / lb)');

  const WeightUnit(this.label);
  final String label;

  static WeightUnit fromName(String? value) =>
      WeightUnit.values.firstWhere((e) => e.name == value, orElse: () => WeightUnit.metric);
}

enum AppThemeChoice {
  system('System'),
  light('Light'),
  dark('Dark');

  const AppThemeChoice(this.label);
  final String label;

  ThemeMode get themeMode => switch (this) {
        AppThemeChoice.system => ThemeMode.system,
        AppThemeChoice.light => ThemeMode.light,
        AppThemeChoice.dark => ThemeMode.dark,
      };

  static AppThemeChoice fromName(String? value) =>
      AppThemeChoice.values.firstWhere((e) => e.name == value, orElse: () => AppThemeChoice.system);
}

enum ChecklistFilter {
  all('All'),
  unpacked('Unpacked'),
  packed('Packed'),
  essentials('Essentials');

  const ChecklistFilter(this.label);
  final String label;
}

enum ChecklistSort {
  category('Category'),
  unpackedFirst('Unpacked First'),
  alphabetical('A–Z'),
  heaviestFirst('Heaviest First'),
  bag('By Bag');

  const ChecklistSort(this.label);
  final String label;
}
