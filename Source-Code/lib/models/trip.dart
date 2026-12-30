import '../core/app_constants.dart';
import '../utils/formatters.dart';
import 'departure_task.dart';
import 'luggage_bag.dart';
import 'packing_item.dart';

class Trip {
  const Trip({
    required this.id,
    required this.name,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.tripType,
    required this.climate,
    required this.transport,
    this.travelers = 1,
    this.activities = const [],
    this.notes = '',
    this.isArchived = false,
    this.items = const [],
    this.bags = const [],
    this.departureTasks = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final TripType tripType;
  final ClimateType climate;
  final TransportMode transport;
  final int travelers;
  final List<ActivityType> activities;
  final String notes;
  final bool isArchived;
  final List<PackingItem> items;
  final List<LuggageBag> bags;
  final List<DepartureTask> departureTasks;
  final DateTime createdAt;
  final DateTime updatedAt;

  int get durationDays => AppFormatters.tripDays(startDate, endDate);

  int get totalItems => items.length;
  int get packedItems => items.where((i) => i.isPacked).length;
  int get unpackedItems => totalItems - packedItems;
  int get remainingEssentials => items.where((i) => i.isEssential && !i.isPacked).length;

  double get packingProgress => totalItems == 0 ? 0.0 : packedItems / totalItems;

  int get totalWeightGrams => items.fold<int>(0, (sum, i) => sum + i.totalWeightGrams);
  int get packedWeightGrams =>
      items.where((i) => i.isPacked).fold<int>(0, (sum, i) => sum + i.totalWeightGrams);

  int get doneDepartureTasks => departureTasks.where((t) => t.isDone).length;

  int weightForBag(String bagId) =>
      items.where((i) => i.bagId == bagId).fold<int>(0, (sum, i) => sum + i.totalWeightGrams);

  bool get isPast {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    return today.isAfter(end);
  }

  Trip copyWith({
    String? id,
    String? name,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    TripType? tripType,
    ClimateType? climate,
    TransportMode? transport,
    int? travelers,
    List<ActivityType>? activities,
    String? notes,
    bool? isArchived,
    List<PackingItem>? items,
    List<LuggageBag>? bags,
    List<DepartureTask>? departureTasks,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Trip(
      id: id ?? this.id,
      name: name ?? this.name,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      tripType: tripType ?? this.tripType,
      climate: climate ?? this.climate,
      transport: transport ?? this.transport,
      travelers: travelers ?? this.travelers,
      activities: activities ?? this.activities,
      notes: notes ?? this.notes,
      isArchived: isArchived ?? this.isArchived,
      items: items ?? this.items,
      bags: bags ?? this.bags,
      departureTasks: departureTasks ?? this.departureTasks,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'destination': destination,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'tripType': tripType.name,
        'climate': climate.name,
        'transport': transport.name,
        'travelers': travelers,
        'activities': activities.map((e) => e.name).toList(),
        'notes': notes,
        'isArchived': isArchived,
        'items': items.map((e) => e.toJson()).toList(),
        'bags': bags.map((e) => e.toJson()).toList(),
        'departureTasks': departureTasks.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Trip.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final start = DateTime.tryParse((json['startDate'] as String?) ?? '') ?? now;
    final parsedEnd = DateTime.tryParse((json['endDate'] as String?) ?? '') ?? start;
    final end = parsedEnd.isBefore(start) ? start : parsedEnd;

    final rawActivities = (json['activities'] as List<dynamic>?) ?? const [];
    final activities = <ActivityType>[];
    for (final entry in rawActivities) {
      final parsed = ActivityType.tryFromName(entry as String?);
      if (parsed != null && !activities.contains(parsed)) {
        activities.add(parsed);
      }
    }

    final rawItems = (json['items'] as List<dynamic>?) ?? const [];
    final rawBags = (json['bags'] as List<dynamic>?) ?? const [];
    final rawTasks = (json['departureTasks'] as List<dynamic>?) ?? const [];

    return Trip(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Untitled Trip',
      destination: (json['destination'] as String?) ?? '',
      startDate: start,
      endDate: end,
      tripType: TripType.fromName(json['tripType'] as String?),
      climate: ClimateType.fromName(json['climate'] as String?),
      transport: TransportMode.fromName(json['transport'] as String?),
      travelers: ((json['travelers'] as num?)?.toInt() ?? 1).clamp(1, AppConstants.maxTravelers),
      activities: activities,
      notes: (json['notes'] as String?) ?? '',
      isArchived: (json['isArchived'] as bool?) ?? false,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(PackingItem.fromJson)
          .toList(),
      bags: rawBags
          .whereType<Map<String, dynamic>>()
          .map(LuggageBag.fromJson)
          .toList(),
      departureTasks: rawTasks
          .whereType<Map<String, dynamic>>()
          .map(DepartureTask.fromJson)
          .toList(),
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ?? now,
      updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ?? now,
    );
  }
}
