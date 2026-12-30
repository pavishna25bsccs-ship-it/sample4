import '../core/app_constants.dart';
import 'app_settings.dart';
import 'packing_template.dart';
import 'trip.dart';

class BackupPayload {
  const BackupPayload({
    required this.app,
    required this.schemaVersion,
    required this.exportedAt,
    required this.trips,
    required this.customTemplates,
    required this.settings,
  });

  final String app;
  final int schemaVersion;
  final DateTime exportedAt;
  final List<Trip> trips;
  final List<PackingTemplate> customTemplates;
  final AppSettings settings;

  Map<String, dynamic> toJson() => {
        'app': app,
        'schemaVersion': schemaVersion,
        'exportedAt': exportedAt.toIso8601String(),
        'trips': trips.map((e) => e.toJson()).toList(),
        'customTemplates': customTemplates.map((e) => e.toJson()).toList(),
        'settings': settings.toJson(),
      };

  factory BackupPayload.fromJson(Map<String, dynamic> json) {
    final appName = json['app'] as String?;
    if (appName != null && appName != AppConstants.appName) {
      throw FormatException('Backup file belongs to "$appName", expected "${AppConstants.appName}".');
    }
    final version = (json['schemaVersion'] as num?)?.toInt() ?? 1;
    if (version > AppConstants.storageSchemaVersion) {
      throw FormatException(
        'Backup schema v$version is newer than supported v${AppConstants.storageSchemaVersion}.',
      );
    }

    final rawTrips = json['trips'];
    final rawTemplates = json['customTemplates'];
    if (rawTrips is! List && rawTemplates is! List) {
      throw const FormatException('Backup JSON must include a "trips" or "customTemplates" list.');
    }

    return BackupPayload(
      app: appName ?? AppConstants.appName,
      schemaVersion: version,
      exportedAt: DateTime.tryParse((json['exportedAt'] as String?) ?? '') ?? DateTime.now(),
      trips: (rawTrips is List ? rawTrips : const [])
          .whereType<Map<String, dynamic>>()
          .map(Trip.fromJson)
          .toList(),
      customTemplates: (rawTemplates is List ? rawTemplates : const [])
          .whereType<Map<String, dynamic>>()
          .map(PackingTemplate.fromJson)
          .map((t) => t.copyWith(isBuiltIn: false))
          .toList(),
      settings: json['settings'] is Map<String, dynamic>
          ? AppSettings.fromJson(json['settings'] as Map<String, dynamic>)
          : const AppSettings(),
    );
  }
}
