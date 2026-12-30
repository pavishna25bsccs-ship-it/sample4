import '../core/app_constants.dart';
import 'packing_item.dart';

class PackingTemplate {
  const PackingTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.tripType,
    required this.climate,
    this.isBuiltIn = false,
    this.items = const [],
  });

  final String id;
  final String name;
  final String description;
  final TripType tripType;
  final ClimateType climate;
  final bool isBuiltIn;
  final List<PackingItem> items;

  PackingTemplate copyWith({
    String? id,
    String? name,
    String? description,
    TripType? tripType,
    ClimateType? climate,
    bool? isBuiltIn,
    List<PackingItem>? items,
  }) {
    return PackingTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      tripType: tripType ?? this.tripType,
      climate: climate ?? this.climate,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'tripType': tripType.name,
        'climate': climate.name,
        'isBuiltIn': isBuiltIn,
        'items': items.map((e) => e.toJson()).toList(),
      };

  factory PackingTemplate.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>?) ?? const [];
    return PackingTemplate(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Template',
      description: (json['description'] as String?) ?? '',
      tripType: TripType.fromName(json['tripType'] as String?),
      climate: ClimateType.fromName(json['climate'] as String?),
      isBuiltIn: (json['isBuiltIn'] as bool?) ?? false,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(PackingItem.fromJson)
          .toList(),
    );
  }
}
