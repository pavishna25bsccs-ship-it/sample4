import '../core/app_constants.dart';

class AppSettings {
  const AppSettings({
    this.themeChoice = AppThemeChoice.system,
    this.weightUnit = WeightUnit.metric,
    this.defaultTravelers = 1,
    this.laundryCycleDays = AppConstants.defaultLaundryCycleDays,
    this.hapticsEnabled = true,
  });

  final AppThemeChoice themeChoice;
  final WeightUnit weightUnit;
  final int defaultTravelers;
  final int laundryCycleDays;
  final bool hapticsEnabled;

  AppSettings copyWith({
    AppThemeChoice? themeChoice,
    WeightUnit? weightUnit,
    int? defaultTravelers,
    int? laundryCycleDays,
    bool? hapticsEnabled,
  }) {
    return AppSettings(
      themeChoice: themeChoice ?? this.themeChoice,
      weightUnit: weightUnit ?? this.weightUnit,
      defaultTravelers: defaultTravelers ?? this.defaultTravelers,
      laundryCycleDays: laundryCycleDays ?? this.laundryCycleDays,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeChoice': themeChoice.name,
        'weightUnit': weightUnit.name,
        'defaultTravelers': defaultTravelers,
        'laundryCycleDays': laundryCycleDays,
        'hapticsEnabled': hapticsEnabled,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        themeChoice: AppThemeChoice.fromName(json['themeChoice'] as String?),
        weightUnit: WeightUnit.fromName(json['weightUnit'] as String?),
        defaultTravelers: ((json['defaultTravelers'] as num?)?.toInt() ?? 1)
            .clamp(1, AppConstants.maxTravelers),
        laundryCycleDays: ((json['laundryCycleDays'] as num?)?.toInt() ??
                AppConstants.defaultLaundryCycleDays)
            .clamp(AppConstants.minLaundryCycleDays, AppConstants.maxLaundryCycleDays),
        hapticsEnabled: (json['hapticsEnabled'] as bool?) ?? true,
      );
}
