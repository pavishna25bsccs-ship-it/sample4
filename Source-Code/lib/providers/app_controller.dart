import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/seed_catalog.dart';
import '../models/models.dart';
import '../services/backup_service.dart';
import '../services/packing_rule_engine.dart';
import '../services/repositories.dart';
import '../utils/id_generator.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._repository);

  final SettingsRepository _repository;
  AppSettings _settings = const AppSettings();
  bool _loaded = false;

  AppSettings get settings => _settings;
  bool get isLoaded => _loaded;
  ThemeMode get themeMode => _settings.themeChoice.themeMode;
  WeightUnit get weightUnit => _settings.weightUnit;

  Future<void> load() async {
    _settings = await _repository.loadSettings();
    _loaded = true;
    notifyListeners();
  }

  Future<void> update(AppSettings next) async {
    _settings = next;
    notifyListeners();
    await _repository.saveSettings(next);
  }

  Future<void> setThemeChoice(AppThemeChoice choice) =>
      update(_settings.copyWith(themeChoice: choice));

  Future<void> setWeightUnit(WeightUnit unit) =>
      update(_settings.copyWith(weightUnit: unit));

  Future<void> setDefaultTravelers(int value) =>
      update(_settings.copyWith(defaultTravelers: value.clamp(1, AppConstants.maxTravelers)));

  Future<void> setLaundryCycleDays(int days) => update(
        _settings.copyWith(
          laundryCycleDays: days.clamp(
            AppConstants.minLaundryCycleDays,
            AppConstants.maxLaundryCycleDays,
          ),
        ),
      );

  Future<void> setHapticsEnabled(bool enabled) =>
      update(_settings.copyWith(hapticsEnabled: enabled));

  Future<void> reset() async {
    _settings = const AppSettings();
    notifyListeners();
    await _repository.saveSettings(_settings);
  }
}

class TemplatesProvider extends ChangeNotifier {
  TemplatesProvider(this._repository);

  final TemplateRepository _repository;
  List<PackingTemplate> _customTemplates = [];
  bool _loaded = false;

  bool get isLoaded => _loaded;
  List<PackingTemplate> get builtInTemplates => SeedCatalog.builtInTemplates();
  List<PackingTemplate> get customTemplates => List.unmodifiable(_customTemplates);
  List<PackingTemplate> get allTemplates => [...builtInTemplates, ..._customTemplates];

  Future<void> load() async {
    _customTemplates = await _repository.loadCustomTemplates();
    _loaded = true;
    notifyListeners();
  }

  Future<PackingTemplate> addTemplate({
    required String name,
    required String description,
    required TripType tripType,
    required ClimateType climate,
    required List<PackingItem> items,
  }) async {
    final tpl = PackingTemplate(
      id: IdGenerator.next('tpl'),
      name: name.trim(),
      description: description.trim(),
      tripType: tripType,
      climate: climate,
      isBuiltIn: false,
      items: items
          .map(
            (i) => i.copyWith(
              id: IdGenerator.next('titem'),
              isPacked: false,
              clearBagId: true,
              source: 'template',
            ),
          )
          .toList(),
    );
    _customTemplates = [tpl, ..._customTemplates];
    notifyListeners();
    await _repository.saveCustomTemplates(_customTemplates);
    return tpl;
  }

  Future<void> updateTemplate(PackingTemplate updated) async {
    if (updated.isBuiltIn) return;
    _customTemplates = _customTemplates
        .map((t) => t.id == updated.id ? updated.copyWith(isBuiltIn: false) : t)
        .toList();
    notifyListeners();
    await _repository.saveCustomTemplates(_customTemplates);
  }

  Future<PackingTemplate> duplicateTemplate(PackingTemplate source) {
    return addTemplate(
      name: '${source.name} (Copy)',
      description: source.description,
      tripType: source.tripType,
      climate: source.climate,
      items: source.items,
    );
  }

  Future<void> deleteTemplate(String id) async {
    _customTemplates = _customTemplates.where((t) => t.id != id).toList();
    notifyListeners();
    await _repository.saveCustomTemplates(_customTemplates);
  }

  Future<void> replaceAllCustom(List<PackingTemplate> templates) async {
    _customTemplates = templates.map((t) => t.copyWith(isBuiltIn: false)).toList();
    notifyListeners();
    await _repository.saveCustomTemplates(_customTemplates);
  }

  Future<void> mergeCustom(List<PackingTemplate> incoming) async {
    final existingIds = _customTemplates.map((t) => t.id).toSet();
    final merged = List<PackingTemplate>.from(_customTemplates);
    for (final tpl in incoming) {
      if (!existingIds.contains(tpl.id)) {
        merged.add(tpl.copyWith(isBuiltIn: false));
      }
    }
    _customTemplates = merged;
    notifyListeners();
    await _repository.saveCustomTemplates(_customTemplates);
  }

  Future<void> clearAll() async {
    _customTemplates = [];
    notifyListeners();
    await _repository.clear();
  }
}

class TripsProvider extends ChangeNotifier {
  TripsProvider(
    this._repository, {
    this.engine = const PackingRuleEngine(),
    this.backupService = const BackupService(),
  });

  final TripRepository _repository;
  final PackingRuleEngine engine;
  final BackupService backupService;

  List<Trip> _trips = [];
  bool _loaded = false;

  bool get isLoaded => _loaded;
  List<Trip> get allTrips => List.unmodifiable(_trips);

  List<Trip> get activeTrips {
    final list = _trips.where((t) => !t.isArchived).toList();
    list.sort((a, b) => a.startDate.compareTo(b.startDate));
    return list;
  }

  List<Trip> get upcomingTrips {
    final list = activeTrips.where((t) => !t.isPast).toList();
    list.sort((a, b) => a.startDate.compareTo(b.startDate));
    return list;
  }

  List<Trip> get pastTrips {
    final list = activeTrips.where((t) => t.isPast).toList();
    list.sort((a, b) => b.endDate.compareTo(a.endDate));
    return list;
  }

  List<Trip> get archivedTrips {
    final list = _trips.where((t) => t.isArchived).toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  Trip? get nextTrip {
    if (upcomingTrips.isNotEmpty) return upcomingTrips.first;
    if (activeTrips.isNotEmpty) return activeTrips.first;
    return null;
  }

  Trip? byId(String id) {
    for (final trip in _trips) {
      if (trip.id == id) return trip;
    }
    return null;
  }

  Future<void> load() async {
    _trips = await _repository.loadTrips();
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() => _repository.saveTrips(_trips);

  Future<Trip> createTrip({
    required String name,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required TripType tripType,
    required ClimateType climate,
    required TransportMode transport,
    required int travelers,
    required List<ActivityType> activities,
    int laundryCycleDays = AppConstants.defaultLaundryCycleDays,
    String notes = '',
    List<PackingItem>? customInitialItems,
  }) async {
    final now = DateTime.now();
    final safeStart = DateTime(startDate.year, startDate.month, startDate.day);
    final rawEnd = DateTime(endDate.year, endDate.month, endDate.day);
    final safeEnd = rawEnd.isBefore(safeStart) ? safeStart : rawEnd;
    final days = safeEnd.difference(safeStart).inDays + 1;

    final bags = engine.createDefaultBags(durationDays: days, transport: transport);
    final items = customInitialItems != null
        ? customInitialItems
            .map(
              (item) => item.copyWith(
                id: IdGenerator.next('item'),
                isPacked: false,
                bagId: item.bagId ?? (bags.isNotEmpty ? bags.first.id : null),
              ),
            )
            .toList()
        : engine.generateItems(
            durationDays: days,
            tripType: tripType,
            climate: climate,
            transport: transport,
            travelers: travelers,
            activities: activities,
            bags: bags,
            laundryCycleDays: laundryCycleDays,
          );

    final trip = Trip(
      id: IdGenerator.next('trip'),
      name: name.trim(),
      destination: destination.trim(),
      startDate: safeStart,
      endDate: safeEnd,
      tripType: tripType,
      climate: climate,
      transport: transport,
      travelers: travelers.clamp(1, AppConstants.maxTravelers),
      activities: List.unmodifiable(activities),
      notes: notes.trim(),
      items: items,
      bags: bags,
      departureTasks: engine.createDefaultDepartureTasks(),
      createdAt: now,
      updatedAt: now,
    );

    _trips = [trip, ..._trips];
    notifyListeners();
    await _persist();
    return trip;
  }

  Future<void> updateTrip(Trip updated) async {
    final next = updated.copyWith(updatedAt: DateTime.now());
    _trips = _trips.map((t) => t.id == updated.id ? next : t).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> updateTripDetailsAndMerge({
    required Trip existing,
    required String name,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required TripType tripType,
    required ClimateType climate,
    required TransportMode transport,
    required int travelers,
    required List<ActivityType> activities,
    required bool mergeNewSuggestions,
    required int laundryCycleDays,
    String? notes,
  }) async {
    final safeStart = DateTime(startDate.year, startDate.month, startDate.day);
    final rawEnd = DateTime(endDate.year, endDate.month, endDate.day);
    final safeEnd = rawEnd.isBefore(safeStart) ? safeStart : rawEnd;
    final days = safeEnd.difference(safeStart).inDays + 1;

    var items = existing.items;
    if (mergeNewSuggestions) {
      final regenerated = engine.generateItems(
        durationDays: days,
        tripType: tripType,
        climate: climate,
        transport: transport,
        travelers: travelers,
        activities: activities,
        bags: existing.bags,
        laundryCycleDays: laundryCycleDays,
      );
      items = engine.mergeRegeneratedItems(existing: existing.items, regenerated: regenerated);
    }

    await updateTrip(
      existing.copyWith(
        name: name.trim(),
        destination: destination.trim(),
        startDate: safeStart,
        endDate: safeEnd,
        tripType: tripType,
        climate: climate,
        transport: transport,
        travelers: travelers.clamp(1, AppConstants.maxTravelers),
        activities: List.unmodifiable(activities),
        notes: notes ?? existing.notes,
        items: items,
      ),
    );
  }

  Future<Trip> duplicateTrip(Trip source) async {
    final now = DateTime.now();
    final bagMap = <String, String>{};
    final copiedBags = source.bags.map((bag) {
      final newId = IdGenerator.next('bag');
      bagMap[bag.id] = newId;
      return bag.copyWith(id: newId);
    }).toList();

    final copiedItems = source.items
        .map(
          (item) => item.copyWith(
            id: IdGenerator.next('item'),
            isPacked: false,
            bagId: item.bagId != null ? bagMap[item.bagId!] : null,
            clearBagId: item.bagId == null || !bagMap.containsKey(item.bagId),
          ),
        )
        .toList();

    final copiedTasks = source.departureTasks
        .map((t) => t.copyWith(id: IdGenerator.next('task'), isDone: false))
        .toList();

    final copy = source.copyWith(
      id: IdGenerator.next('trip'),
      name: '${source.name} (Copy)',
      isArchived: false,
      bags: copiedBags,
      items: copiedItems,
      departureTasks: copiedTasks,
      createdAt: now,
      updatedAt: now,
    );

    _trips = [copy, ..._trips];
    notifyListeners();
    await _persist();
    return copy;
  }

  Future<void> setArchived(String tripId, bool archived) async {
    final trip = byId(tripId);
    if (trip == null) return;
    await updateTrip(trip.copyWith(isArchived: archived));
  }

  Future<Trip?> deleteTrip(String tripId) async {
    final target = byId(tripId);
    if (target == null) return null;
    _trips = _trips.where((t) => t.id != tripId).toList();
    notifyListeners();
    await _persist();
    return target;
  }

  Future<void> restoreTrip(Trip trip) async {
    if (byId(trip.id) != null) return;
    _trips = [trip, ..._trips];
    notifyListeners();
    await _persist();
  }

  // --- Packing item operations ---

  Future<void> toggleItemPacked(String tripId, String itemId) async {
    final trip = byId(tripId);
    if (trip == null) return;
    final items = trip.items
        .map((i) => i.id == itemId ? i.copyWith(isPacked: !i.isPacked) : i)
        .toList();
    await updateTrip(trip.copyWith(items: items));
  }

  Future<void> addItem(String tripId, PackingItem item) async {
    final trip = byId(tripId);
    if (trip == null) return;
    final created = item.id.isEmpty ? item.copyWith(id: IdGenerator.next('item')) : item;
    await updateTrip(trip.copyWith(items: [...trip.items, created]));
  }

  Future<void> updateItem(String tripId, PackingItem updated) async {
    final trip = byId(tripId);
    if (trip == null) return;
    final items = trip.items.map((i) => i.id == updated.id ? updated : i).toList();
    await updateTrip(trip.copyWith(items: items));
  }

  Future<PackingItem?> deleteItem(String tripId, String itemId) async {
    final trip = byId(tripId);
    if (trip == null) return null;
    PackingItem? removed;
    final remaining = <PackingItem>[];
    for (final item in trip.items) {
      if (item.id == itemId) {
        removed = item;
      } else {
        remaining.add(item);
      }
    }
    if (removed == null) return null;
    await updateTrip(trip.copyWith(items: remaining));
    return removed;
  }

  Future<void> setCategoryPacked(String tripId, String categoryId, bool packed) async {
    final trip = byId(tripId);
    if (trip == null) return;
    final items = trip.items
        .map((i) => i.categoryId == categoryId ? i.copyWith(isPacked: packed) : i)
        .toList();
    await updateTrip(trip.copyWith(items: items));
  }

  Future<void> setAllPacked(String tripId, bool packed) async {
    final trip = byId(tripId);
    if (trip == null) return;
    final items = trip.items.map((i) => i.copyWith(isPacked: packed)).toList();
    await updateTrip(trip.copyWith(items: items));
  }

  Future<void> adjustItemQuantity(String tripId, String itemId, int delta) async {
    final trip = byId(tripId);
    if (trip == null) return;
    final items = trip.items.map((i) {
      if (i.id != itemId) return i;
      final nextQty = (i.quantity + delta).clamp(1, 999);
      return i.copyWith(quantity: nextQty);
    }).toList();
    await updateTrip(trip.copyWith(items: items));
  }

  // --- Bag operations ---

  Future<void> addBag(String tripId, LuggageBag bag) async {
    final trip = byId(tripId);
    if (trip == null) return;
    final created = bag.id.isEmpty ? bag.copyWith(id: IdGenerator.next('bag')) : bag;
    await updateTrip(trip.copyWith(bags: [...trip.bags, created]));
  }

  Future<void> updateBag(String tripId, LuggageBag updated) async {
    final trip = byId(tripId);
    if (trip == null) return;
    final bags = trip.bags.map((b) => b.id == updated.id ? updated : b).toList();
    await updateTrip(trip.copyWith(bags: bags));
  }

  Future<void> deleteBag(String tripId, String bagId) async {
    final trip = byId(tripId);
    if (trip == null) return;
    final bags = trip.bags.where((b) => b.id != bagId).toList();
    final items = trip.items
        .map((i) => i.bagId == bagId ? i.copyWith(clearBagId: true) : i)
        .toList();
    await updateTrip(trip.copyWith(bags: bags, items: items));
  }

  // --- Departure tasks & notes ---

  Future<void> toggleDepartureTask(String tripId, String taskId) async {
    final trip = byId(tripId);
    if (trip == null) return;
    final tasks = trip.departureTasks
        .map((t) => t.id == taskId ? t.copyWith(isDone: !t.isDone) : t)
        .toList();
    await updateTrip(trip.copyWith(departureTasks: tasks));
  }

  Future<void> addDepartureTask(String tripId, String title) async {
    final trip = byId(tripId);
    final trimmed = title.trim();
    if (trip == null || trimmed.isEmpty) return;
    final next = DepartureTask(id: IdGenerator.next('task'), title: trimmed);
    await updateTrip(trip.copyWith(departureTasks: [...trip.departureTasks, next]));
  }

  Future<void> deleteDepartureTask(String tripId, String taskId) async {
    final trip = byId(tripId);
    if (trip == null) return;
    final tasks = trip.departureTasks.where((t) => t.id != taskId).toList();
    await updateTrip(trip.copyWith(departureTasks: tasks));
  }

  Future<void> updateNotes(String tripId, String notes) async {
    final trip = byId(tripId);
    if (trip == null) return;
    await updateTrip(trip.copyWith(notes: notes));
  }

  // --- Backup / sample / reset ---

  Future<void> replaceAllTrips(List<Trip> trips) async {
    _trips = List<Trip>.from(trips);
    notifyListeners();
    await _persist();
  }

  Future<void> mergeTrips(List<Trip> incoming) async {
    final existingIds = _trips.map((t) => t.id).toSet();
    final merged = List<Trip>.from(_trips);
    for (final trip in incoming) {
      if (!existingIds.contains(trip.id)) {
        merged.add(trip);
      }
    }
    _trips = merged;
    notifyListeners();
    await _persist();
  }

  Future<void> loadSampleTrip({int laundryCycleDays = AppConstants.defaultLaundryCycleDays}) async {
    final start = DateTime.now().add(const Duration(days: 12));
    final end = start.add(const Duration(days: 5));
    await createTrip(
      name: 'Kyoto Spring Escape',
      destination: 'Kyoto, Japan',
      startDate: start,
      endDate: end,
      tripType: TripType.international,
      climate: ClimateType.mixed,
      transport: TransportMode.flight,
      travelers: 2,
      activities: const [ActivityType.photography, ActivityType.workRemote],
      laundryCycleDays: laundryCycleDays,
      notes: 'Hotel check-in 3:00 PM · Download offline transit map before flight.',
    );
  }

  Future<void> clearAll() async {
    _trips = [];
    notifyListeners();
    await _repository.clear();
  }
}

/// Groups the app's repositories and providers for clean constructor injection.
class PackSmartController {
  PackSmartController({
    required this.trips,
    required this.templates,
    required this.settings,
  });

  final TripsProvider trips;
  final TemplatesProvider templates;
  final SettingsProvider settings;

  Future<void> initialize() async {
    await Future.wait([
      settings.load(),
      templates.load(),
      trips.load(),
    ]);
  }
}
