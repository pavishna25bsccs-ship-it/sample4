import 'dart:convert';

import '../core/app_constants.dart';
import '../core/seed_catalog.dart';
import '../models/models.dart';
import '../utils/formatters.dart';

class BackupService {
  const BackupService();

  String encodeBackup({
    required List<Trip> trips,
    required List<PackingTemplate> customTemplates,
    required AppSettings settings,
  }) {
    final payload = BackupPayload(
      app: AppConstants.appName,
      schemaVersion: AppConstants.storageSchemaVersion,
      exportedAt: DateTime.now(),
      trips: trips,
      customTemplates: customTemplates.where((t) => !t.isBuiltIn).toList(),
      settings: settings,
    );
    return const JsonEncoder.withIndent('  ').convert(payload.toJson());
  }

  BackupPayload decodeAndValidate(String rawJson) {
    final trimmed = rawJson.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Paste a PackSmart backup JSON first.');
    }
    final decoded = jsonDecode(trimmed);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup JSON must be an object.');
    }
    return BackupPayload.fromJson(decoded);
  }

  String formatTripAsPlainText(Trip trip, WeightUnit unit) {
    final buf = StringBuffer()
      ..writeln('${trip.name} — ${trip.destination}')
      ..writeln(
        '${AppFormatters.dateRange(trip.startDate, trip.endDate)} '
        '(${AppFormatters.plural(trip.durationDays, 'day')}, '
        '${AppFormatters.plural(trip.travelers, 'traveler')})',
      )
      ..writeln(
        'Progress: ${trip.packedItems}/${trip.totalItems} packed '
        '· Total weight: ${AppFormatters.formatWeight(trip.totalWeightGrams, unit)}',
      )
      ..writeln();

    final byCategory = <String, List<PackingItem>>{};
    for (final item in trip.items) {
      byCategory.putIfAbsent(item.categoryId, () => []).add(item);
    }

    final sortedCats = SeedCatalog.categories.where((c) => byCategory.containsKey(c.id));
    for (final cat in sortedCats) {
      buf.writeln('[${cat.name}]');
      for (final item in byCategory[cat.id]!) {
        final mark = item.isPacked ? 'x' : ' ';
        final star = item.isEssential ? ' *' : '';
        final qty = item.quantity > 1 ? ' x${item.quantity}' : '';
        final wt = item.totalWeightGrams > 0
            ? ' (${AppFormatters.formatWeight(item.totalWeightGrams, unit)})'
            : '';
        buf.writeln('- [$mark] ${item.name}$qty$star$wt');
      }
      buf.writeln();
    }

    if (trip.departureTasks.isNotEmpty) {
      buf.writeln('[Pre-Departure]');
      for (final task in trip.departureTasks) {
        buf.writeln('- [${task.isDone ? 'x' : ' '}] ${task.title}');
      }
    }

    return buf.toString().trimRight();
  }
}
