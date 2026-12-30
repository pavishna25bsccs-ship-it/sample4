import '../core/app_constants.dart';

class LuggageBag {
  const LuggageBag({
    required this.id,
    required this.name,
    required this.type,
    required this.weightLimitGrams,
  });

  final String id;
  final String name;
  final BagType type;
  final int weightLimitGrams;

  LuggageBag copyWith({
    String? id,
    String? name,
    BagType? type,
    int? weightLimitGrams,
  }) {
    return LuggageBag(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      weightLimitGrams: weightLimitGrams ?? this.weightLimitGrams,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'weightLimitGrams': weightLimitGrams,
      };

  factory LuggageBag.fromJson(Map<String, dynamic> json) => LuggageBag(
        id: (json['id'] as String?) ?? '',
        name: (json['name'] as String?) ?? 'Bag',
        type: BagType.fromName(json['type'] as String?),
        weightLimitGrams: ((json['weightLimitGrams'] as num?)?.toInt() ?? 7000).clamp(0, 100000),
      );
}
