class PackingItem {
  const PackingItem({
    required this.id,
    required this.name,
    required this.categoryId,
    this.quantity = 1,
    this.unitWeightGrams = 0,
    this.isPacked = false,
    this.isEssential = false,
    this.bagId,
    this.note = '',
    this.source = 'generated',
  });

  final String id;
  final String name;
  final String categoryId;
  final int quantity;
  final int unitWeightGrams;
  final bool isPacked;
  final bool isEssential;
  final String? bagId;
  final String note;
  final String source; // 'generated' | 'template' | 'custom'

  int get totalWeightGrams => (quantity < 1 ? 1 : quantity) * (unitWeightGrams < 0 ? 0 : unitWeightGrams);

  PackingItem copyWith({
    String? id,
    String? name,
    String? categoryId,
    int? quantity,
    int? unitWeightGrams,
    bool? isPacked,
    bool? isEssential,
    String? bagId,
    bool clearBagId = false,
    String? note,
    String? source,
  }) {
    return PackingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      quantity: quantity ?? this.quantity,
      unitWeightGrams: unitWeightGrams ?? this.unitWeightGrams,
      isPacked: isPacked ?? this.isPacked,
      isEssential: isEssential ?? this.isEssential,
      bagId: clearBagId ? null : (bagId ?? this.bagId),
      note: note ?? this.note,
      source: source ?? this.source,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categoryId': categoryId,
        'quantity': quantity,
        'unitWeightGrams': unitWeightGrams,
        'isPacked': isPacked,
        'isEssential': isEssential,
        'bagId': bagId,
        'note': note,
        'source': source,
      };

  factory PackingItem.fromJson(Map<String, dynamic> json) => PackingItem(
        id: (json['id'] as String?) ?? '',
        name: (json['name'] as String?) ?? 'Item',
        categoryId: (json['categoryId'] as String?) ?? 'gear',
        quantity: ((json['quantity'] as num?)?.toInt() ?? 1).clamp(1, 999),
        unitWeightGrams: ((json['unitWeightGrams'] as num?)?.toInt() ?? 0).clamp(0, 100000),
        isPacked: (json['isPacked'] as bool?) ?? false,
        isEssential: (json['isEssential'] as bool?) ?? false,
        bagId: json['bagId'] as String?,
        note: (json['note'] as String?) ?? '',
        source: (json['source'] as String?) ?? 'custom',
      );
}
