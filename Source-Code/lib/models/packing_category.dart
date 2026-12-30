import 'package:material_ui/material_ui.dart';

class PackingCategory {
  const PackingCategory({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    required this.colorValue,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final int iconCodePoint;
  final int colorValue;
  final int sortOrder;

  Color get color => Color(colorValue);

  IconData get icon {
    // Map known category IDs to const IconData for tree-shaking safety on web/release.
    return switch (id) {
      'documents' => Icons.badge_outlined,
      'clothing' => Icons.checkroom_outlined,
      'toiletries' => Icons.clean_hands_outlined,
      'electronics' => Icons.devices_outlined,
      'health' => Icons.medical_services_outlined,
      'shoes' => Icons.ice_skating_outlined,
      'accessories' => Icons.watch_outlined,
      'gear' => Icons.backpack_outlined,
      'food' => Icons.fastfood_outlined,
      'kids' => Icons.child_care_outlined,
      _ => Icons.label_outline,
    };
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'iconCodePoint': iconCodePoint,
        'colorValue': colorValue,
        'sortOrder': sortOrder,
      };

  factory PackingCategory.fromJson(Map<String, dynamic> json) => PackingCategory(
        id: (json['id'] as String?) ?? 'gear',
        name: (json['name'] as String?) ?? 'Misc',
        iconCodePoint: (json['iconCodePoint'] as num?)?.toInt() ?? 0xe8b8,
        colorValue: (json['colorValue'] as num?)?.toInt() ?? 0xFF0F766E,
        sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 99,
      );
}
