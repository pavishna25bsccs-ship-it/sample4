import 'package:flutter_test/flutter_test.dart';
import 'package:packsmart/core/app_constants.dart';
import 'package:packsmart/core/seed_catalog.dart';
import 'package:packsmart/models/models.dart';
import 'package:packsmart/services/packing_rule_engine.dart';

void main() {
  const engine = PackingRuleEngine();

  test('Seed catalog has unique IDs, valid categories, and non-negative weights', () {
    final categoryIds = SeedCatalog.categories.map((c) => c.id).toSet();
    expect(categoryIds.length, SeedCatalog.categories.length);

    final ruleIds = <String>{};
    for (final rule in SeedCatalog.itemRules) {
      expect(ruleIds.add(rule.id), isTrue, reason: 'Duplicate rule id: ${rule.id}');
      expect(categoryIds.contains(rule.categoryId), isTrue, reason: 'Unknown category: ${rule.categoryId}');
      expect(rule.weightGrams, greaterThanOrEqualTo(0));
    }
    expect(SeedCatalog.itemRules.length, greaterThanOrEqualTo(100));
  });

  test('Generates climate, trip type, and activity-specific items without duplicates', () {
    final bags = engine.createDefaultBags(durationDays: 10, transport: TransportMode.flight);
    final items = engine.generateItems(
      durationDays: 10,
      tripType: TripType.international,
      climate: ClimateType.cold,
      transport: TransportMode.flight,
      travelers: 2,
      activities: const [ActivityType.winterSports, ActivityType.photography],
      bags: bags,
      laundryCycleDays: 7,
    );

    final names = items.map((i) => i.name.toLowerCase()).toList();
    expect(names.toSet().length, names.length);
    expect(items.any((i) => i.name.contains('Passport')), isTrue);
    expect(items.any((i) => i.name.contains('Insulated Winter Jacket')), isTrue);
    expect(items.any((i) => i.name.contains('Ski Goggles')), isTrue);
    expect(items.any((i) => i.name.contains('Camera')), isTrue);

    // Underwear scales per day capped at laundryCycleDays (7) * travelers (2) = 14
    final underwear = items.firstWhere((i) => i.name == 'Underwear');
    expect(underwear.quantity, 14);
  });

  test('mergeRegeneratedItems preserves custom items and packed states', () {
    const existing = [
      PackingItem(
        id: 'a',
        name: 'Underwear',
        categoryId: 'clothing',
        quantity: 9,
        isPacked: true,
        source: 'generated',
      ),
      PackingItem(
        id: 'b',
        name: 'Lucky Hat',
        categoryId: 'accessories',
        isPacked: false,
        source: 'custom',
      ),
    ];
    const regenerated = [
      PackingItem(
        id: 'c',
        name: 'Underwear',
        categoryId: 'clothing',
        quantity: 5,
        isPacked: false,
      ),
      PackingItem(
        id: 'd',
        name: 'Swimsuit',
        categoryId: 'clothing',
        quantity: 1,
      ),
    ];

    final merged = engine.mergeRegeneratedItems(existing: existing, regenerated: regenerated);
    expect(merged.length, 3);
    final underwear = merged.firstWhere((i) => i.name == 'Underwear');
    expect(underwear.quantity, 9);
    expect(underwear.isPacked, isTrue);
    expect(merged.any((i) => i.name == 'Lucky Hat'), isTrue);
    expect(merged.any((i) => i.name == 'Swimsuit'), isTrue);
  });
}
