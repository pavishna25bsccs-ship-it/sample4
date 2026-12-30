import 'dart:math';

import '../core/app_constants.dart';
import '../core/seed_catalog.dart';
import '../models/models.dart';
import '../utils/id_generator.dart';

class PackingRuleEngine {
  const PackingRuleEngine();

  List<LuggageBag> createDefaultBags({
    required int durationDays,
    required TransportMode transport,
  }) {
    final bags = <LuggageBag>[
      LuggageBag(
        id: IdGenerator.next('bag'),
        name: 'Personal Item',
        type: BagType.personal,
        weightLimitGrams: BagType.personal.defaultLimitGrams,
      ),
      LuggageBag(
        id: IdGenerator.next('bag'),
        name: 'Carry-On',
        type: BagType.carryOn,
        weightLimitGrams: BagType.carryOn.defaultLimitGrams,
      ),
    ];

    if (durationDays >= 4 || transport == TransportMode.roadTrip) {
      bags.add(
        LuggageBag(
          id: IdGenerator.next('bag'),
          name: 'Checked Bag',
          type: BagType.checked,
          weightLimitGrams: BagType.checked.defaultLimitGrams,
        ),
      );
    }

    if (durationDays >= 3) {
      bags.add(
        LuggageBag(
          id: IdGenerator.next('bag'),
          name: 'Daypack',
          type: BagType.daypack,
          weightLimitGrams: BagType.daypack.defaultLimitGrams,
        ),
      );
    }
    return bags;
  }

  List<DepartureTask> createDefaultDepartureTasks() {
    return SeedCatalog.defaultDepartureTaskTitles
        .map((title) => DepartureTask(id: IdGenerator.next('task'), title: title))
        .toList();
  }

  List<PackingItem> generateItems({
    required int durationDays,
    required TripType tripType,
    required ClimateType climate,
    required TransportMode transport,
    required int travelers,
    required List<ActivityType> activities,
    required List<LuggageBag> bags,
    int laundryCycleDays = AppConstants.defaultLaundryCycleDays,
  }) {
    final safeDays = durationDays.clamp(1, AppConstants.maxTripDays);
    final safeTravelers = travelers.clamp(1, AppConstants.maxTravelers);
    final safeCap = laundryCycleDays.clamp(
      AppConstants.minLaundryCycleDays,
      AppConstants.maxLaundryCycleDays,
    );

    String? findBagId(BagType preferred) {
      for (final bag in bags) {
        if (bag.type == preferred) return bag.id;
      }
      if (preferred == BagType.daypack) {
        for (final bag in bags) {
          if (bag.type == BagType.personal || bag.type == BagType.carryOn) return bag.id;
        }
      }
      if (preferred == BagType.checked) {
        for (final bag in bags) {
          if (bag.type == BagType.carryOn) return bag.id;
        }
      }
      return bags.isNotEmpty ? bags.first.id : null;
    }

    final seenNames = <String>{};
    final result = <PackingItem>[];

    for (final rule in SeedCatalog.itemRules) {
      if (safeDays < rule.minDays) continue;
      if (!_matchesRule(rule, tripType, climate, transport, activities)) continue;

      final normalized = rule.name.trim().toLowerCase();
      if (!seenNames.add(normalized)) continue;

      final qty = _computeQuantity(rule, safeDays, safeTravelers, safeCap);
      result.add(
        PackingItem(
          id: IdGenerator.next('item'),
          name: rule.name,
          categoryId: rule.categoryId,
          quantity: qty,
          unitWeightGrams: rule.weightGrams,
          isEssential: rule.isEssential,
          bagId: findBagId(rule.defaultBag),
          note: rule.note,
          source: 'generated',
        ),
      );
    }

    return result;
  }

  /// Merges freshly generated suggestions with existing trip items without
  /// wiping out custom items, packed check-offs, or edited quantities/notes.
  List<PackingItem> mergeRegeneratedItems({
    required List<PackingItem> existing,
    required List<PackingItem> regenerated,
  }) {
    final existingByName = {
      for (final item in existing) item.name.trim().toLowerCase(): item,
    };
    final merged = List<PackingItem>.from(existing);
    for (final candidate in regenerated) {
      final key = candidate.name.trim().toLowerCase();
      if (!existingByName.containsKey(key)) {
        merged.add(candidate);
      }
    }
    return merged;
  }

  bool _matchesRule(
    CatalogItemRule rule,
    TripType tripType,
    ClimateType climate,
    TransportMode transport,
    List<ActivityType> activities,
  ) {
    if (rule.alwaysInclude) return true;
    final hasAnyCondition = rule.tripTypes.isNotEmpty ||
        rule.climates.isNotEmpty ||
        rule.transports.isNotEmpty ||
        rule.activities.isNotEmpty;
    if (!hasAnyCondition) return false;

    if (rule.tripTypes.contains(tripType)) return true;
    if (rule.climates.contains(climate)) return true;
    if (rule.transports.contains(transport)) return true;
    for (final activity in activities) {
      if (rule.activities.contains(activity)) return true;
    }
    return false;
  }

  int _computeQuantity(
    CatalogItemRule rule,
    int days,
    int travelers,
    int laundryCycleDays,
  ) {
    final effectiveDays = min(days, laundryCycleDays);
    var qty = switch (rule.quantityMode) {
      QuantityMode.fixed => rule.baseQty,
      QuantityMode.perDayCapped => max(1, effectiveDays),
      QuantityMode.perTwoDaysCapped => max(1, (effectiveDays / 2).ceil()),
      QuantityMode.perThreeDaysCapped => max(1, (effectiveDays / 3).ceil()),
    };
    if (rule.scalePerTraveler) {
      qty *= travelers;
    }
    return qty.clamp(1, 99);
  }
}
