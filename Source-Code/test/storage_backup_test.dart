import 'package:flutter_test/flutter_test.dart';
import 'package:packsmart/core/app_constants.dart';
import 'package:packsmart/models/models.dart';
import 'package:packsmart/providers/app_controller.dart';
import 'package:packsmart/services/backup_service.dart';
import 'package:packsmart/services/repositories.dart';
import 'package:packsmart/services/storage_service.dart';
import 'package:packsmart/utils/formatters.dart';

void main() {
  test('AppFormatters formats metric and imperial weights accurately', () {
    expect(AppFormatters.formatWeight(500, WeightUnit.metric), '500 g');
    expect(AppFormatters.formatWeight(2450, WeightUnit.metric), '2.45 kg');
    expect(AppFormatters.formatWeight(1000, WeightUnit.imperial), '2.20 lb');
    expect(AppFormatters.tripDays(DateTime(2026, 5, 1), DateTime(2026, 5, 4)), 4);
  });

  test('Repositories persist and recover safely from corrupt JSON', () async {
    final storage = InMemoryStorageService();
    final tripRepo = TripRepository(storage);
    final settingsRepo = SettingsRepository(storage);
    final tplRepo = TemplateRepository(storage);

    await storage.writeString(AppConstants.storageKeyTrips, '{not valid json');
    expect(await tripRepo.loadTrips(), isEmpty);

    final tripsProvider = TripsProvider(tripRepo);
    await tripsProvider.createTrip(
      name: 'Goa Retreat',
      destination: 'Goa, India',
      startDate: DateTime(2026, 12, 20),
      endDate: DateTime(2026, 12, 24),
      tripType: TripType.beach,
      climate: ClimateType.tropical,
      transport: TransportMode.flight,
      travelers: 2,
      activities: const [ActivityType.swimming],
    );

    final reloaded = await tripRepo.loadTrips();
    expect(reloaded.length, 1);
    expect(reloaded.first.name, 'Goa Retreat');
    expect(reloaded.first.items, isNotEmpty);

    await settingsRepo.saveSettings(
      const AppSettings(themeChoice: AppThemeChoice.dark, weightUnit: WeightUnit.imperial),
    );
    final loadedSettings = await settingsRepo.loadSettings();
    expect(loadedSettings.themeChoice, AppThemeChoice.dark);
    expect(loadedSettings.weightUnit, WeightUnit.imperial);

    await tplRepo.saveCustomTemplates([
      const PackingTemplate(
        id: 'c1',
        name: 'My Weekend',
        description: 'Custom',
        tripType: TripType.cityBreak,
        climate: ClimateType.mild,
        items: [PackingItem(id: 'i1', name: 'Journal', categoryId: 'gear')],
      ),
    ]);
    final loadedTpls = await tplRepo.loadCustomTemplates();
    expect(loadedTpls.length, 1);
    expect(loadedTpls.first.isBuiltIn, isFalse);
  });

  test('BackupService encodes, validates, rejects wrong app, and formats plain text', () {
    const backup = BackupService();
    final now = DateTime(2026, 12, 1);
    final trip = Trip(
      id: 't1',
      name: 'Test Trip',
      destination: 'Tokyo',
      startDate: now,
      endDate: now.add(const Duration(days: 3)),
      tripType: TripType.cityBreak,
      climate: ClimateType.mild,
      transport: TransportMode.flight,
      items: const [
        PackingItem(id: 'p1', name: 'Passport', categoryId: 'documents', isEssential: true, unitWeightGrams: 60),
      ],
      departureTasks: const [DepartureTask(id: 'd1', title: 'Lock doors')],
      createdAt: now,
      updatedAt: now,
    );

    final json = backup.encodeBackup(
      trips: [trip],
      customTemplates: const [],
      settings: const AppSettings(),
    );
    final decoded = backup.decodeAndValidate(json);
    expect(decoded.trips.length, 1);
    expect(decoded.trips.first.name, 'Test Trip');

    expect(
      () => backup.decodeAndValidate('{"app":"OtherApp","trips":[]}'),
      throwsFormatException,
    );

    final text = backup.formatTripAsPlainText(trip, WeightUnit.metric);
    expect(text, contains('Test Trip — Tokyo'));
    expect(text, contains('Passport * (60 g)'));
    expect(text, contains('[Pre-Departure]'));
  });
}
