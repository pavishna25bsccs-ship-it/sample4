import 'dart:convert';

import '../core/app_constants.dart';
import '../models/models.dart';
import 'storage_service.dart';

class TripRepository {
  TripRepository(this._storage);

  final StorageService _storage;

  Future<List<Trip>> loadTrips() async {
    final raw = await _storage.readString(AppConstants.storageKeyTrips);
    if (raw == null || raw.trim().isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      final list = switch (decoded) {
        Map<String, dynamic> map when map['items'] is List => map['items'] as List<dynamic>,
        List<dynamic> direct => direct,
        _ => const [],
      };
      return list.whereType<Map<String, dynamic>>().map(Trip.fromJson).toList();
    } catch (_) {
      // Recover safely from corrupted local JSON instead of crashing the app.
      return [];
    }
  }

  Future<void> saveTrips(List<Trip> trips) async {
    final envelope = {
      'schemaVersion': AppConstants.storageSchemaVersion,
      'updatedAt': DateTime.now().toIso8601String(),
      'items': trips.map((t) => t.toJson()).toList(),
    };
    await _storage.writeString(AppConstants.storageKeyTrips, jsonEncode(envelope));
  }

  Future<void> clear() => _storage.remove(AppConstants.storageKeyTrips);
}

class TemplateRepository {
  TemplateRepository(this._storage);

  final StorageService _storage;

  Future<List<PackingTemplate>> loadCustomTemplates() async {
    final raw = await _storage.readString(AppConstants.storageKeyTemplates);
    if (raw == null || raw.trim().isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      final list = switch (decoded) {
        Map<String, dynamic> map when map['items'] is List => map['items'] as List<dynamic>,
        List<dynamic> direct => direct,
        _ => const [],
      };
      return list
          .whereType<Map<String, dynamic>>()
          .map(PackingTemplate.fromJson)
          .map((t) => t.copyWith(isBuiltIn: false))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCustomTemplates(List<PackingTemplate> templates) async {
    final envelope = {
      'schemaVersion': AppConstants.storageSchemaVersion,
      'updatedAt': DateTime.now().toIso8601String(),
      'items': templates.where((t) => !t.isBuiltIn).map((t) => t.toJson()).toList(),
    };
    await _storage.writeString(AppConstants.storageKeyTemplates, jsonEncode(envelope));
  }

  Future<void> clear() => _storage.remove(AppConstants.storageKeyTemplates);
}

class SettingsRepository {
  SettingsRepository(this._storage);

  final StorageService _storage;

  Future<AppSettings> loadSettings() async {
    final raw = await _storage.readString(AppConstants.storageKeySettings);
    if (raw == null || raw.trim().isEmpty) return const AppSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final payload = decoded['settings'] is Map<String, dynamic>
            ? decoded['settings'] as Map<String, dynamic>
            : decoded;
        return AppSettings.fromJson(payload);
      }
      return const AppSettings();
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    final envelope = {
      'schemaVersion': AppConstants.storageSchemaVersion,
      'updatedAt': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
    };
    await _storage.writeString(AppConstants.storageKeySettings, jsonEncode(envelope));
  }

  Future<void> clear() => _storage.remove(AppConstants.storageKeySettings);
}
