import '../models/models.dart';
import 'app_constants.dart';

class CatalogItemRule {
  const CatalogItemRule({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.weightGrams,
    this.isEssential = false,
    this.defaultBag = BagType.checked,
    this.quantityMode = QuantityMode.fixed,
    this.baseQty = 1,
    this.scalePerTraveler = false,
    this.alwaysInclude = false,
    this.tripTypes = const [],
    this.climates = const [],
    this.transports = const [],
    this.activities = const [],
    this.minDays = 1,
    this.note = '',
  });

  final String id;
  final String name;
  final String categoryId;
  final int weightGrams;
  final bool isEssential;
  final BagType defaultBag;
  final QuantityMode quantityMode;
  final int baseQty;
  final bool scalePerTraveler;
  final bool alwaysInclude;
  final List<TripType> tripTypes;
  final List<ClimateType> climates;
  final List<TransportMode> transports;
  final List<ActivityType> activities;
  final int minDays;
  final String note;
}

enum QuantityMode {
  fixed,
  perDayCapped,
  perTwoDaysCapped,
  perThreeDaysCapped,
}

class GuideSection {
  const GuideSection({
    required this.title,
    required this.subtitle,
    required this.tips,
  });

  final String title;
  final String subtitle;
  final List<String> tips;
}

abstract final class SeedCatalog {
  static const List<PackingCategory> categories = [
    PackingCategory(id: 'documents', name: 'Documents', iconCodePoint: 0xea67, colorValue: 0xFF0F766E, sortOrder: 1),
    PackingCategory(id: 'clothing', name: 'Clothing', iconCodePoint: 0xe15c, colorValue: 0xFF0284C7, sortOrder: 2),
    PackingCategory(id: 'toiletries', name: 'Toiletries', iconCodePoint: 0xf21f, colorValue: 0xFF7C3AED, sortOrder: 3),
    PackingCategory(id: 'electronics', name: 'Electronics', iconCodePoint: 0xe1b1, colorValue: 0xFF1D4ED8, sortOrder: 4),
    PackingCategory(id: 'health', name: 'Health & Meds', iconCodePoint: 0xe3d2, colorValue: 0xFFDC2626, sortOrder: 5),
    PackingCategory(id: 'shoes', name: 'Shoes', iconCodePoint: 0xe52e, colorValue: 0xFF92400E, sortOrder: 6),
    PackingCategory(id: 'accessories', name: 'Accessories', iconCodePoint: 0xe6d6, colorValue: 0xFFD97706, sortOrder: 7),
    PackingCategory(id: 'gear', name: 'Gear & Bags', iconCodePoint: 0xe0b7, colorValue: 0xFF15803D, sortOrder: 8),
    PackingCategory(id: 'food', name: 'Food & Hydration', iconCodePoint: 0xe261, colorValue: 0xFFEA580C, sortOrder: 9),
    PackingCategory(id: 'kids', name: 'Family & Baby', iconCodePoint: 0xe167, colorValue: 0xFFBE123C, sortOrder: 10),
  ];

  static PackingCategory categoryById(String id) {
    return categories.firstWhere(
      (c) => c.id == id,
      orElse: () => categories.firstWhere((c) => c.id == 'gear'),
    );
  }

  static const List<CatalogItemRule> itemRules = [
    // --- Documents ---
    CatalogItemRule(id: 'doc_id', name: 'Government ID / Driver License', categoryId: 'documents', weightGrams: 15, isEssential: true, defaultBag: BagType.personal, alwaysInclude: true, scalePerTraveler: true),
    CatalogItemRule(id: 'doc_wallet', name: 'Wallet, Cards & Emergency Cash', categoryId: 'documents', weightGrams: 120, isEssential: true, defaultBag: BagType.personal, alwaysInclude: true),
    CatalogItemRule(id: 'doc_tickets', name: 'Tickets / Boarding Passes (Offline Copy)', categoryId: 'documents', weightGrams: 10, isEssential: true, defaultBag: BagType.personal, alwaysInclude: true),
    CatalogItemRule(id: 'doc_hotel', name: 'Accommodation Confirmation', categoryId: 'documents', weightGrams: 10, isEssential: true, defaultBag: BagType.personal, alwaysInclude: true),
    CatalogItemRule(id: 'doc_insurance', name: 'Travel Insurance Policy', categoryId: 'documents', weightGrams: 15, defaultBag: BagType.personal, tripTypes: [TripType.international, TripType.hiking]),
    CatalogItemRule(id: 'doc_passport', name: 'Passport & Visa Copies', categoryId: 'documents', weightGrams: 60, isEssential: true, defaultBag: BagType.personal, scalePerTraveler: true, tripTypes: [TripType.international, TripType.cruise]),
    CatalogItemRule(id: 'doc_intl_permit', name: 'International Driving Permit', categoryId: 'documents', weightGrams: 25, defaultBag: BagType.personal, tripTypes: [TripType.international]),
    CatalogItemRule(id: 'doc_customs', name: 'Vaccination / Entry Records', categoryId: 'documents', weightGrams: 15, defaultBag: BagType.personal, tripTypes: [TripType.international]),
    CatalogItemRule(id: 'doc_work_badge', name: 'Work Badge & Business Cards', categoryId: 'documents', weightGrams: 30, isEssential: true, defaultBag: BagType.personal, tripTypes: [TripType.business]),
    CatalogItemRule(id: 'doc_road_rc', name: 'Vehicle Registration & Insurance', categoryId: 'documents', weightGrams: 30, isEssential: true, defaultBag: BagType.personal, transports: [TransportMode.roadTrip]),
    CatalogItemRule(id: 'doc_trail_permit', name: 'Park / Trail Permit', categoryId: 'documents', weightGrams: 10, defaultBag: BagType.personal, tripTypes: [TripType.hiking], activities: [ActivityType.camping]),
    CatalogItemRule(id: 'doc_emergency_list', name: 'Emergency Contacts Card', categoryId: 'documents', weightGrams: 10, defaultBag: BagType.personal, alwaysInclude: true),

    // --- Clothing (always) ---
    CatalogItemRule(id: 'clo_underwear', name: 'Underwear', categoryId: 'clothing', weightGrams: 55, isEssential: true, alwaysInclude: true, quantityMode: QuantityMode.perDayCapped, scalePerTraveler: true),
    CatalogItemRule(id: 'clo_socks', name: 'Everyday Socks (Pairs)', categoryId: 'clothing', weightGrams: 50, isEssential: true, alwaysInclude: true, quantityMode: QuantityMode.perDayCapped, scalePerTraveler: true),
    CatalogItemRule(id: 'clo_tops', name: 'T-Shirts / Casual Tops', categoryId: 'clothing', weightGrams: 170, isEssential: true, alwaysInclude: true, quantityMode: QuantityMode.perDayCapped, scalePerTraveler: true),
    CatalogItemRule(id: 'clo_bottoms', name: 'Pants / Jeans / Shorts', categoryId: 'clothing', weightGrams: 380, isEssential: true, alwaysInclude: true, quantityMode: QuantityMode.perThreeDaysCapped, scalePerTraveler: true),
    CatalogItemRule(id: 'clo_sleepwear', name: 'Sleepwear / Pajamas', categoryId: 'clothing', weightGrams: 260, alwaysInclude: true, quantityMode: QuantityMode.fixed, baseQty: 1, scalePerTraveler: true),
    CatalogItemRule(id: 'clo_lounge', name: 'Light Sweater / Hoodie', categoryId: 'clothing', weightGrams: 420, alwaysInclude: true, defaultBag: BagType.carryOn),
    CatalogItemRule(id: 'clo_belt', name: 'Belt', categoryId: 'clothing', weightGrams: 150, alwaysInclude: true),
    CatalogItemRule(id: 'clo_laundry_bag', name: 'Packable Laundry Bag', categoryId: 'clothing', weightGrams: 60, minDays: 3, alwaysInclude: true),

    // --- Clothing (climate) ---
    CatalogItemRule(id: 'clo_shorts', name: 'Shorts', categoryId: 'clothing', weightGrams: 220, quantityMode: QuantityMode.perTwoDaysCapped, climates: [ClimateType.warm, ClimateType.tropical], tripTypes: [TripType.beach]),
    CatalogItemRule(id: 'clo_linen', name: 'Breathable Shirt / Sundress', categoryId: 'clothing', weightGrams: 210, quantityMode: QuantityMode.perTwoDaysCapped, climates: [ClimateType.warm, ClimateType.tropical]),
    CatalogItemRule(id: 'clo_thermals', name: 'Thermal Base Layer Set', categoryId: 'clothing', weightGrams: 320, isEssential: true, quantityMode: QuantityMode.perThreeDaysCapped, climates: [ClimateType.cold, ClimateType.mixed], activities: [ActivityType.winterSports]),
    CatalogItemRule(id: 'clo_coat', name: 'Insulated Winter Jacket', categoryId: 'clothing', weightGrams: 950, isEssential: true, defaultBag: BagType.carryOn, climates: [ClimateType.cold], activities: [ActivityType.winterSports]),
    CatalogItemRule(id: 'clo_fleece', name: 'Mid-Layer Fleece / Wool Sweater', categoryId: 'clothing', weightGrams: 430, climates: [ClimateType.cold, ClimateType.mixed], tripTypes: [TripType.hiking]),
    CatalogItemRule(id: 'clo_beanie', name: 'Warm Beanie / Hat', categoryId: 'clothing', weightGrams: 90, climates: [ClimateType.cold], activities: [ActivityType.winterSports]),
    CatalogItemRule(id: 'clo_gloves', name: 'Insulated Gloves', categoryId: 'clothing', weightGrams: 130, climates: [ClimateType.cold], activities: [ActivityType.winterSports]),
    CatalogItemRule(id: 'clo_scarf', name: 'Scarf / Neck Gaiter', categoryId: 'clothing', weightGrams: 110, climates: [ClimateType.cold, ClimateType.mixed]),
    CatalogItemRule(id: 'clo_rain_jacket', name: 'Packable Rain Jacket', categoryId: 'clothing', weightGrams: 310, isEssential: true, defaultBag: BagType.daypack, climates: [ClimateType.rainy, ClimateType.tropical, ClimateType.mixed], tripTypes: [TripType.hiking]),
    CatalogItemRule(id: 'clo_wool_socks', name: 'Merino Hiking Socks (Pairs)', categoryId: 'clothing', weightGrams: 75, quantityMode: QuantityMode.perTwoDaysCapped, tripTypes: [TripType.hiking], climates: [ClimateType.cold]),

    // --- Clothing (trip types / activities) ---
    CatalogItemRule(id: 'clo_blazer', name: 'Blazer / Suit Jacket', categoryId: 'clothing', weightGrams: 720, isEssential: true, tripTypes: [TripType.business], activities: [ActivityType.formal]),
    CatalogItemRule(id: 'clo_dress_shirt', name: 'Dress Shirts / Blouses', categoryId: 'clothing', weightGrams: 260, quantityMode: QuantityMode.perTwoDaysCapped, tripTypes: [TripType.business]),
    CatalogItemRule(id: 'clo_dress_pants', name: 'Tailored Trousers / Skirt', categoryId: 'clothing', weightGrams: 420, quantityMode: QuantityMode.perThreeDaysCapped, tripTypes: [TripType.business]),
    CatalogItemRule(id: 'clo_formal_outfit', name: 'Formal Evening Outfit', categoryId: 'clothing', weightGrams: 680, isEssential: true, activities: [ActivityType.formal], tripTypes: [TripType.cruise]),
    CatalogItemRule(id: 'clo_tie', name: 'Tie / Evening Accessory', categoryId: 'clothing', weightGrams: 60, tripTypes: [TripType.business], activities: [ActivityType.formal]),
    CatalogItemRule(id: 'clo_swimsuit', name: 'Swimsuit / Swim Trunks', categoryId: 'clothing', weightGrams: 180, isEssential: true, baseQty: 2, tripTypes: [TripType.beach, TripType.cruise], activities: [ActivityType.swimming]),
    CatalogItemRule(id: 'clo_coverup', name: 'Beach Cover-Up / Rash Guard', categoryId: 'clothing', weightGrams: 210, tripTypes: [TripType.beach], activities: [ActivityType.swimming]),
    CatalogItemRule(id: 'clo_workout', name: 'Workout Set (Top + Shorts)', categoryId: 'clothing', weightGrams: 260, quantityMode: QuantityMode.perThreeDaysCapped, activities: [ActivityType.gym]),
    CatalogItemRule(id: 'clo_ski_pants', name: 'Waterproof Ski / Snow Pants', categoryId: 'clothing', weightGrams: 690, isEssential: true, activities: [ActivityType.winterSports]),
    CatalogItemRule(id: 'clo_hike_pants', name: 'Quick-Dry Hiking Pants', categoryId: 'clothing', weightGrams: 340, quantityMode: QuantityMode.perThreeDaysCapped, tripTypes: [TripType.hiking]),
    CatalogItemRule(id: 'clo_compression', name: 'Compression Socks (Long Flight)', categoryId: 'clothing', weightGrams: 80, defaultBag: BagType.personal, transports: [TransportMode.flight], tripTypes: [TripType.international]),

    // --- Toiletries ---
    CatalogItemRule(id: 'toi_toothbrush', name: 'Toothbrush', categoryId: 'toiletries', weightGrams: 25, isEssential: true, defaultBag: BagType.carryOn, alwaysInclude: true, scalePerTraveler: true),
    CatalogItemRule(id: 'toi_toothpaste', name: 'Travel Toothpaste (<=100ml)', categoryId: 'toiletries', weightGrams: 75, isEssential: true, defaultBag: BagType.carryOn, alwaysInclude: true),
    CatalogItemRule(id: 'toi_deodorant', name: 'Deodorant', categoryId: 'toiletries', weightGrams: 70, isEssential: true, defaultBag: BagType.carryOn, alwaysInclude: true, scalePerTraveler: true),
    CatalogItemRule(id: 'toi_soap', name: 'Body Wash / Bar Soap', categoryId: 'toiletries', weightGrams: 100, alwaysInclude: true),
    CatalogItemRule(id: 'toi_shampoo', name: 'Shampoo & Conditioner (Travel)', categoryId: 'toiletries', weightGrams: 160, alwaysInclude: true),
    CatalogItemRule(id: 'toi_brush', name: 'Hairbrush / Comb', categoryId: 'toiletries', weightGrams: 65, alwaysInclude: true),
    CatalogItemRule(id: 'toi_lip_balm', name: 'Lip Balm', categoryId: 'toiletries', weightGrams: 15, defaultBag: BagType.personal, alwaysInclude: true),
    CatalogItemRule(id: 'toi_moisturizer', name: 'Face Wash & Moisturizer', categoryId: 'toiletries', weightGrams: 130, defaultBag: BagType.carryOn, alwaysInclude: true),
    CatalogItemRule(id: 'toi_razor', name: 'Razor & Shaving Gel', categoryId: 'toiletries', weightGrams: 95, minDays: 2, alwaysInclude: true),
    CatalogItemRule(id: 'toi_nails', name: 'Nail Clippers & Tweezers', categoryId: 'toiletries', weightGrams: 40, minDays: 4, alwaysInclude: true),
    CatalogItemRule(id: 'toi_sunscreen', name: 'Sunscreen SPF 50', categoryId: 'toiletries', weightGrams: 150, isEssential: true, defaultBag: BagType.daypack, climates: [ClimateType.warm, ClimateType.tropical], tripTypes: [TripType.beach, TripType.hiking], activities: [ActivityType.swimming, ActivityType.winterSports]),
    CatalogItemRule(id: 'toi_aftersun', name: 'Aloe / After-Sun Lotion', categoryId: 'toiletries', weightGrams: 120, tripTypes: [TripType.beach], climates: [ClimateType.tropical]),
    CatalogItemRule(id: 'toi_repellent', name: 'Insect Repellent', categoryId: 'toiletries', weightGrams: 110, climates: [ClimateType.tropical, ClimateType.rainy], tripTypes: [TripType.hiking], activities: [ActivityType.camping]),
    CatalogItemRule(id: 'toi_tissues', name: 'Pocket Tissues & Wet Wipes', categoryId: 'toiletries', weightGrams: 90, defaultBag: BagType.personal, alwaysInclude: true),
    CatalogItemRule(id: 'toi_sanitizer', name: 'Hand Sanitizer (<=100ml)', categoryId: 'toiletries', weightGrams: 60, isEssential: true, defaultBag: BagType.personal, alwaysInclude: true),
    CatalogItemRule(id: 'toi_floss', name: 'Dental Floss', categoryId: 'toiletries', weightGrams: 15, minDays: 3, alwaysInclude: true),
    CatalogItemRule(id: 'toi_perfume', name: 'Travel Fragrance', categoryId: 'toiletries', weightGrams: 45, tripTypes: [TripType.business], activities: [ActivityType.formal]),
    CatalogItemRule(id: 'toi_quick_towel', name: 'Microfiber Quick-Dry Towel', categoryId: 'toiletries', weightGrams: 220, tripTypes: [TripType.beach, TripType.hiking], activities: [ActivityType.swimming, ActivityType.camping]),
    CatalogItemRule(id: 'toi_liquids_bag', name: 'Clear 1L Quart Liquids Pouch', categoryId: 'toiletries', weightGrams: 35, defaultBag: BagType.carryOn, transports: [TransportMode.flight]),
    CatalogItemRule(id: 'toi_detergent', name: 'Travel Laundry Sheets', categoryId: 'toiletries', weightGrams: 45, minDays: 7, alwaysInclude: true),

    // --- Electronics ---
    CatalogItemRule(id: 'ele_phone', name: 'Smartphone', categoryId: 'electronics', weightGrams: 200, isEssential: true, defaultBag: BagType.personal, alwaysInclude: true, scalePerTraveler: true),
    CatalogItemRule(id: 'ele_charger', name: 'Phone Charger & USB Cable', categoryId: 'electronics', weightGrams: 110, isEssential: true, defaultBag: BagType.personal, alwaysInclude: true),
    CatalogItemRule(id: 'ele_powerbank', name: 'Power Bank (Carry-On Only)', categoryId: 'electronics', weightGrams: 260, isEssential: true, defaultBag: BagType.personal, alwaysInclude: true, note: 'Keep lithium power banks out of checked bags.'),
    CatalogItemRule(id: 'ele_headphones', name: 'Headphones / Earbuds', categoryId: 'electronics', weightGrams: 180, defaultBag: BagType.personal, alwaysInclude: true),
    CatalogItemRule(id: 'ele_multi_usb', name: 'Multi-Port Wall Charger', categoryId: 'electronics', weightGrams: 140, minDays: 2, alwaysInclude: true),
    CatalogItemRule(id: 'ele_adapter', name: 'Universal Travel Power Adapter', categoryId: 'electronics', weightGrams: 160, isEssential: true, defaultBag: BagType.carryOn, tripTypes: [TripType.international, TripType.cruise]),
    CatalogItemRule(id: 'ele_laptop', name: 'Laptop & Sleeve', categoryId: 'electronics', weightGrams: 1450, isEssential: true, defaultBag: BagType.personal, tripTypes: [TripType.business], activities: [ActivityType.workRemote]),
    CatalogItemRule(id: 'ele_laptop_charger', name: 'Laptop Charger & Mouse', categoryId: 'electronics', weightGrams: 380, defaultBag: BagType.personal, tripTypes: [TripType.business], activities: [ActivityType.workRemote]),
    CatalogItemRule(id: 'ele_hdmi', name: 'HDMI / USB-C Hub Dongle', categoryId: 'electronics', weightGrams: 95, defaultBag: BagType.personal, tripTypes: [TripType.business], activities: [ActivityType.workRemote]),
    CatalogItemRule(id: 'ele_camera', name: 'Camera & Extra Batteries', categoryId: 'electronics', weightGrams: 680, defaultBag: BagType.daypack, activities: [ActivityType.photography]),
    CatalogItemRule(id: 'ele_sd_cards', name: 'Memory Cards & Card Reader', categoryId: 'electronics', weightGrams: 40, defaultBag: BagType.daypack, activities: [ActivityType.photography]),
    CatalogItemRule(id: 'ele_tripod', name: 'Compact Tripod', categoryId: 'electronics', weightGrams: 420, activities: [ActivityType.photography]),
    CatalogItemRule(id: 'ele_watch_chg', name: 'Smartwatch Charger', categoryId: 'electronics', weightGrams: 45, minDays: 2, alwaysInclude: true),
    CatalogItemRule(id: 'ele_car_chg', name: 'Car Phone Mount & Charger', categoryId: 'electronics', weightGrams: 130, transports: [TransportMode.roadTrip]),
    CatalogItemRule(id: 'ele_headlamp', name: 'Headlamp / Flashlight + Batteries', categoryId: 'electronics', weightGrams: 120, isEssential: true, defaultBag: BagType.daypack, tripTypes: [TripType.hiking], activities: [ActivityType.camping]),
    CatalogItemRule(id: 'ele_tracker', name: 'Luggage Tracker Tag', categoryId: 'electronics', weightGrams: 15, transports: [TransportMode.flight], tripTypes: [TripType.international]),
    CatalogItemRule(id: 'ele_offline_maps', name: 'E-Reader / Tablet (Offline)', categoryId: 'electronics', weightGrams: 240, defaultBag: BagType.personal, transports: [TransportMode.flight, TransportMode.train]),

    // --- Health & Meds ---
    CatalogItemRule(id: 'hea_prescriptions', name: 'Prescription Medications', categoryId: 'health', weightGrams: 90, isEssential: true, defaultBag: BagType.personal, alwaysInclude: true, note: 'Carry in original labeled containers.'),
    CatalogItemRule(id: 'hea_pain_relief', name: 'Pain / Fever Reliever', categoryId: 'health', weightGrams: 35, defaultBag: BagType.carryOn, alwaysInclude: true),
    CatalogItemRule(id: 'hea_bandaids', name: 'First-Aid Pouch (Bandages, Antiseptic)', categoryId: 'health', weightGrams: 110, isEssential: true, defaultBag: BagType.daypack, alwaysInclude: true),
    CatalogItemRule(id: 'hea_allergy', name: 'Antihistamine / Allergy Tablets', categoryId: 'health', weightGrams: 30, alwaysInclude: true),
    CatalogItemRule(id: 'hea_motion', name: 'Motion Sickness Relief', categoryId: 'health', weightGrams: 30, transports: [TransportMode.cruise, TransportMode.roadTrip, TransportMode.bus]),
    CatalogItemRule(id: 'hea_stomach', name: 'Electrolytes & Stomach Relief', categoryId: 'health', weightGrams: 75, tripTypes: [TripType.international, TripType.hiking], climates: [ClimateType.tropical]),
    CatalogItemRule(id: 'hea_blister', name: 'Blister Plasters / Foot Tape', categoryId: 'health', weightGrams: 35, tripTypes: [TripType.hiking, TripType.cityBreak]),
    CatalogItemRule(id: 'hea_masks', name: 'Face Masks', categoryId: 'health', weightGrams: 25, defaultBag: BagType.personal, transports: [TransportMode.flight, TransportMode.train]),
    CatalogItemRule(id: 'hea_contacts', name: 'Spare Glasses / Contact Lens Solution', categoryId: 'health', weightGrams: 140, defaultBag: BagType.carryOn, minDays: 2, alwaysInclude: true),
    CatalogItemRule(id: 'hea_water_tabs', name: 'Water Purification Tablets / Filter', categoryId: 'health', weightGrams: 85, tripTypes: [TripType.hiking], activities: [ActivityType.camping]),
    CatalogItemRule(id: 'hea_vitamins', name: 'Daily Vitamins', categoryId: 'health', weightGrams: 60, minDays: 3, alwaysInclude: true),
    CatalogItemRule(id: 'hea_thermometer', name: 'Compact Thermometer', categoryId: 'health', weightGrams: 40, tripTypes: [TripType.family]),

    // --- Shoes ---
    CatalogItemRule(id: 'sho_walking', name: 'Comfortable Walking Sneakers', categoryId: 'shoes', weightGrams: 760, isEssential: true, alwaysInclude: true),
    CatalogItemRule(id: 'sho_sandals', name: 'Sandals / Flip-Flops', categoryId: 'shoes', weightGrams: 320, climates: [ClimateType.warm, ClimateType.tropical], tripTypes: [TripType.beach, TripType.cruise], activities: [ActivityType.swimming]),
    CatalogItemRule(id: 'sho_dress', name: 'Dress Shoes / Loafers', categoryId: 'shoes', weightGrams: 820, tripTypes: [TripType.business], activities: [ActivityType.formal]),
    CatalogItemRule(id: 'sho_hiking', name: 'Hiking Boots / Trail Shoes', categoryId: 'shoes', weightGrams: 1120, isEssential: true, tripTypes: [TripType.hiking]),
    CatalogItemRule(id: 'sho_gym', name: 'Training / Running Shoes', categoryId: 'shoes', weightGrams: 640, activities: [ActivityType.gym]),
    CatalogItemRule(id: 'sho_winter', name: 'Waterproof Winter Boots', categoryId: 'shoes', weightGrams: 1180, climates: [ClimateType.cold], activities: [ActivityType.winterSports]),
    CatalogItemRule(id: 'sho_bag', name: 'Shoe Storage Pouches', categoryId: 'shoes', weightGrams: 55, alwaysInclude: true),
    CatalogItemRule(id: 'sho_slippers', name: 'Hotel / Cabin Slippers', categoryId: 'shoes', weightGrams: 160, tripTypes: [TripType.cruise, TripType.family]),

    // --- Accessories ---
    CatalogItemRule(id: 'acc_sunglasses', name: 'Sunglasses & Case', categoryId: 'accessories', weightGrams: 95, defaultBag: BagType.personal, alwaysInclude: true),
    CatalogItemRule(id: 'acc_watch', name: 'Watch', categoryId: 'accessories', weightGrams: 65, defaultBag: BagType.personal, alwaysInclude: true),
    CatalogItemRule(id: 'acc_sun_hat', name: 'Sun Hat / Cap', categoryId: 'accessories', weightGrams: 90, climates: [ClimateType.warm, ClimateType.tropical], tripTypes: [TripType.beach, TripType.hiking]),
    CatalogItemRule(id: 'acc_umbrella', name: 'Compact Travel Umbrella', categoryId: 'accessories', weightGrams: 280, defaultBag: BagType.daypack, climates: [ClimateType.rainy, ClimateType.mixed], tripTypes: [TripType.cityBreak]),
    CatalogItemRule(id: 'acc_goggles', name: 'Swim Goggles', categoryId: 'accessories', weightGrams: 65, activities: [ActivityType.swimming]),
    CatalogItemRule(id: 'acc_ski_goggles', name: 'Ski Goggles', categoryId: 'accessories', weightGrams: 180, activities: [ActivityType.winterSports]),
    CatalogItemRule(id: 'acc_jewelry', name: 'Travel Jewelry Roll', categoryId: 'accessories', weightGrams: 120, defaultBag: BagType.personal, activities: [ActivityType.formal]),
    CatalogItemRule(id: 'acc_neck_pillow', name: 'Travel Pillow, Eye Mask & Earplugs', categoryId: 'accessories', weightGrams: 290, defaultBag: BagType.personal, transports: [TransportMode.flight, TransportMode.train, TransportMode.bus]),
    CatalogItemRule(id: 'acc_keys', name: 'House & Car Keys', categoryId: 'accessories', weightGrams: 80, isEssential: true, defaultBag: BagType.personal, alwaysInclude: true),
    CatalogItemRule(id: 'acc_dry_bag', name: 'Waterproof Phone Pouch / Dry Bag', categoryId: 'accessories', weightGrams: 110, tripTypes: [TripType.beach, TripType.hiking], climates: [ClimateType.rainy]),

    // --- Gear & Bags ---
    CatalogItemRule(id: 'gea_daypack', name: 'Foldable Daypack / Tote', categoryId: 'gear', weightGrams: 240, defaultBag: BagType.carryOn, alwaysInclude: true),
    CatalogItemRule(id: 'gea_cubes', name: 'Packing Cubes Set', categoryId: 'gear', weightGrams: 280, alwaysInclude: true),
    CatalogItemRule(id: 'gea_lock', name: 'TSA Luggage Lock', categoryId: 'gear', weightGrams: 65, transports: [TransportMode.flight], tripTypes: [TripType.international]),
    CatalogItemRule(id: 'gea_scale', name: 'Pocket Luggage Scale', categoryId: 'gear', weightGrams: 105, transports: [TransportMode.flight]),
    CatalogItemRule(id: 'gea_pen', name: 'Pen & Pocket Notebook', categoryId: 'gear', weightGrams: 85, defaultBag: BagType.personal, alwaysInclude: true),
    CatalogItemRule(id: 'gea_sewing', name: 'Mini Sewing Kit & Safety Pins', categoryId: 'gear', weightGrams: 35, minDays: 5, tripTypes: [TripType.business, TripType.international]),
    CatalogItemRule(id: 'gea_tent', name: 'Tent, Poles & Stakes', categoryId: 'gear', weightGrams: 2100, isEssential: true, activities: [ActivityType.camping]),
    CatalogItemRule(id: 'gea_sleep_bag', name: 'Sleeping Bag & Pad', categoryId: 'gear', weightGrams: 1450, isEssential: true, activities: [ActivityType.camping]),
    CatalogItemRule(id: 'gea_stove', name: 'Camp Stove & Lighter', categoryId: 'gear', weightGrams: 380, activities: [ActivityType.camping]),
    CatalogItemRule(id: 'gea_poles', name: 'Trekking Poles', categoryId: 'gear', weightGrams: 520, tripTypes: [TripType.hiking]),
    CatalogItemRule(id: 'gea_gym_towel', name: 'Gym Towel & Padlock', categoryId: 'gear', weightGrams: 210, activities: [ActivityType.gym]),
    CatalogItemRule(id: 'gea_beach_mat', name: 'Sand-Free Beach Mat', categoryId: 'gear', weightGrams: 390, tripTypes: [TripType.beach]),
    CatalogItemRule(id: 'gea_road_kit', name: 'Roadside Emergency Kit & Jumper', categoryId: 'gear', weightGrams: 1500, transports: [TransportMode.roadTrip]),
    CatalogItemRule(id: 'gea_rain_cover', name: 'Backpack Rain Cover', categoryId: 'gear', weightGrams: 120, tripTypes: [TripType.hiking], climates: [ClimateType.rainy]),
    CatalogItemRule(id: 'gea_lanyard', name: 'Cabin Keycard Lanyard', categoryId: 'gear', weightGrams: 25, tripTypes: [TripType.cruise]),

    // --- Food & Hydration ---
    CatalogItemRule(id: 'foo_bottle', name: 'Reusable Water Bottle', categoryId: 'food', weightGrams: 220, isEssential: true, defaultBag: BagType.daypack, alwaysInclude: true, scalePerTraveler: true),
    CatalogItemRule(id: 'foo_snacks', name: 'Travel Snacks / Protein Bars', categoryId: 'food', weightGrams: 260, defaultBag: BagType.personal, alwaysInclude: true),
    CatalogItemRule(id: 'foo_electrolyte', name: 'Hydration / Electrolyte Packets', categoryId: 'food', weightGrams: 60, climates: [ClimateType.warm, ClimateType.tropical], tripTypes: [TripType.hiking], activities: [ActivityType.gym]),
    CatalogItemRule(id: 'foo_cooler', name: 'Insulated Cooler Bag & Ice Packs', categoryId: 'food', weightGrams: 680, transports: [TransportMode.roadTrip], tripTypes: [TripType.family]),
    CatalogItemRule(id: 'foo_utensils', name: 'Reusable Utensils & Napkins', categoryId: 'food', weightGrams: 85, tripTypes: [TripType.hiking], activities: [ActivityType.camping]),
    CatalogItemRule(id: 'foo_coffee', name: 'Travel Mug / Instant Coffee', categoryId: 'food', weightGrams: 190, transports: [TransportMode.roadTrip], activities: [ActivityType.camping]),
    CatalogItemRule(id: 'foo_trail_food', name: 'Trail Meals & Energy Mix', categoryId: 'food', weightGrams: 650, tripTypes: [TripType.hiking], activities: [ActivityType.camping]),
    CatalogItemRule(id: 'foo_gum', name: 'Chewing Gum / Mints', categoryId: 'food', weightGrams: 40, defaultBag: BagType.personal, transports: [TransportMode.flight]),

    // --- Family & Baby ---
    CatalogItemRule(id: 'kid_diapers', name: 'Diapers & Changing Pad', categoryId: 'kids', weightGrams: 480, isEssential: true, defaultBag: BagType.daypack, quantityMode: QuantityMode.perDayCapped, activities: [ActivityType.baby]),
    CatalogItemRule(id: 'kid_wipes', name: 'Baby Wipes Pack', categoryId: 'kids', weightGrams: 250, isEssential: true, defaultBag: BagType.daypack, activities: [ActivityType.baby]),
    CatalogItemRule(id: 'kid_formula', name: 'Bottles, Formula & Baby Snacks', categoryId: 'kids', weightGrams: 420, isEssential: true, defaultBag: BagType.personal, activities: [ActivityType.baby]),
    CatalogItemRule(id: 'kid_spare', name: 'Extra Baby Onesies / Bibs', categoryId: 'kids', weightGrams: 210, quantityMode: QuantityMode.perDayCapped, activities: [ActivityType.baby]),
    CatalogItemRule(id: 'kid_stroller', name: 'Travel Stroller / Baby Carrier', categoryId: 'kids', weightGrams: 1200, activities: [ActivityType.baby]),
    CatalogItemRule(id: 'kid_games', name: 'Kids Activities / Coloring / Games', categoryId: 'kids', weightGrams: 320, defaultBag: BagType.personal, tripTypes: [TripType.family]),
    CatalogItemRule(id: 'kid_comfort', name: 'Comfort Toy / Blanket', categoryId: 'kids', weightGrams: 220, defaultBag: BagType.personal, tripTypes: [TripType.family], activities: [ActivityType.baby]),
  ];

  static const List<String> defaultDepartureTaskTitles = [
    'Verify passport, ID & offline tickets',
    'Charge phone, laptop & power bank to 100%',
    'Download offline maps & boarding passes',
    'Empty trash & check refrigerator perishables',
    'Turn off stove, AC/heating & non-essential lights',
    'Lock all windows and doors',
    'Confirm pet / plant care or mail hold',
    'Check luggage weight against carrier limit',
  ];

  static List<PackingTemplate> builtInTemplates() => [
        PackingTemplate(
          id: 'tpl_weekend',
          name: 'Weekend Getaway',
          description: 'Light 2–3 day carry-on essentials for a quick city or resort escape.',
          tripType: TripType.cityBreak,
          climate: ClimateType.mild,
          isBuiltIn: true,
          items: const [
            PackingItem(id: 'tw1', name: 'Government ID & Wallet', categoryId: 'documents', isEssential: true, unitWeightGrams: 130, source: 'template'),
            PackingItem(id: 'tw2', name: 'Tickets / Booking Confirmation', categoryId: 'documents', isEssential: true, unitWeightGrams: 10, source: 'template'),
            PackingItem(id: 'tw3', name: 'T-Shirts / Casual Tops', categoryId: 'clothing', quantity: 3, unitWeightGrams: 170, source: 'template'),
            PackingItem(id: 'tw4', name: 'Pants / Jeans', categoryId: 'clothing', quantity: 1, unitWeightGrams: 400, source: 'template'),
            PackingItem(id: 'tw5', name: 'Underwear & Socks', categoryId: 'clothing', quantity: 3, unitWeightGrams: 105, isEssential: true, source: 'template'),
            PackingItem(id: 'tw6', name: 'Light Jacket', categoryId: 'clothing', quantity: 1, unitWeightGrams: 420, source: 'template'),
            PackingItem(id: 'tw7', name: 'Sleepwear', categoryId: 'clothing', quantity: 1, unitWeightGrams: 240, source: 'template'),
            PackingItem(id: 'tw8', name: 'Toiletries Pouch (Toothbrush, Paste, Deo)', categoryId: 'toiletries', isEssential: true, unitWeightGrams: 240, source: 'template'),
            PackingItem(id: 'tw9', name: 'Phone Charger & Power Bank', categoryId: 'electronics', isEssential: true, unitWeightGrams: 350, source: 'template'),
            PackingItem(id: 'tw10', name: 'Reusable Water Bottle', categoryId: 'food', isEssential: true, unitWeightGrams: 220, source: 'template'),
            PackingItem(id: 'tw11', name: 'Comfortable Walking Shoes', categoryId: 'shoes', isEssential: true, unitWeightGrams: 760, source: 'template'),
            PackingItem(id: 'tw12', name: 'Sunglasses', categoryId: 'accessories', unitWeightGrams: 90, source: 'template'),
          ],
        ),
        PackingTemplate(
          id: 'tpl_business',
          name: 'Business Trip',
          description: 'Workwear, tech kit, chargers, and travel documents ready for meetings.',
          tripType: TripType.business,
          climate: ClimateType.mild,
          isBuiltIn: true,
          items: const [
            PackingItem(id: 'tb1', name: 'Work Badge & Business Cards', categoryId: 'documents', isEssential: true, unitWeightGrams: 30, source: 'template'),
            PackingItem(id: 'tb2', name: 'ID, Wallet & Expense Card', categoryId: 'documents', isEssential: true, unitWeightGrams: 130, source: 'template'),
            PackingItem(id: 'tb3', name: 'Blazer / Suit Jacket', categoryId: 'clothing', isEssential: true, unitWeightGrams: 720, source: 'template'),
            PackingItem(id: 'tb4', name: 'Dress Shirts', categoryId: 'clothing', quantity: 3, unitWeightGrams: 260, source: 'template'),
            PackingItem(id: 'tb5', name: 'Tailored Trousers', categoryId: 'clothing', quantity: 2, unitWeightGrams: 420, source: 'template'),
            PackingItem(id: 'tb6', name: 'Dress Shoes', categoryId: 'shoes', isEssential: true, unitWeightGrams: 820, source: 'template'),
            PackingItem(id: 'tb7', name: 'Underwear & Dress Socks', categoryId: 'clothing', quantity: 4, unitWeightGrams: 100, isEssential: true, source: 'template'),
            PackingItem(id: 'tb8', name: 'Laptop & Sleeve', categoryId: 'electronics', isEssential: true, unitWeightGrams: 1450, source: 'template'),
            PackingItem(id: 'tb9', name: 'Laptop Charger & USB-C Hub', categoryId: 'electronics', isEssential: true, unitWeightGrams: 420, source: 'template'),
            PackingItem(id: 'tb10', name: 'Noise-Canceling Headphones', categoryId: 'electronics', unitWeightGrams: 250, source: 'template'),
            PackingItem(id: 'tb11', name: 'Notebook & Pen', categoryId: 'gear', unitWeightGrams: 110, source: 'template'),
            PackingItem(id: 'tb12', name: 'Travel Toiletries & Fragrance', categoryId: 'toiletries', isEssential: true, unitWeightGrams: 260, source: 'template'),
          ],
        ),
        PackingTemplate(
          id: 'tpl_beach',
          name: 'Beach Holiday',
          description: 'Sun protection, swimwear, airy outfits, and coastal essentials.',
          tripType: TripType.beach,
          climate: ClimateType.tropical,
          isBuiltIn: true,
          items: const [
            PackingItem(id: 'ts1', name: 'Swimsuits', categoryId: 'clothing', quantity: 2, isEssential: true, unitWeightGrams: 180, source: 'template'),
            PackingItem(id: 'ts2', name: 'Breathable Tops / Linen Shirts', categoryId: 'clothing', quantity: 4, unitWeightGrams: 160, source: 'template'),
            PackingItem(id: 'ts3', name: 'Shorts / Sundresses', categoryId: 'clothing', quantity: 3, unitWeightGrams: 210, source: 'template'),
            PackingItem(id: 'ts4', name: 'Flip-Flops / Sandals', categoryId: 'shoes', isEssential: true, unitWeightGrams: 320, source: 'template'),
            PackingItem(id: 'ts5', name: 'Sunscreen SPF 50', categoryId: 'toiletries', isEssential: true, unitWeightGrams: 150, source: 'template'),
            PackingItem(id: 'ts6', name: 'Aloe / After-Sun Gel', categoryId: 'toiletries', unitWeightGrams: 120, source: 'template'),
            PackingItem(id: 'ts7', name: 'Microfiber Beach Towel', categoryId: 'toiletries', unitWeightGrams: 240, source: 'template'),
            PackingItem(id: 'ts8', name: 'Sand-Free Beach Mat', categoryId: 'gear', unitWeightGrams: 390, source: 'template'),
            PackingItem(id: 'ts9', name: 'Sunglasses & Sun Hat', categoryId: 'accessories', isEssential: true, unitWeightGrams: 185, source: 'template'),
            PackingItem(id: 'ts10', name: 'Waterproof Phone Pouch', categoryId: 'accessories', unitWeightGrams: 60, source: 'template'),
            PackingItem(id: 'ts11', name: 'Reusable Water Bottle', categoryId: 'food', isEssential: true, unitWeightGrams: 220, source: 'template'),
            PackingItem(id: 'ts12', name: 'Insect Repellent', categoryId: 'toiletries', unitWeightGrams: 110, source: 'template'),
          ],
        ),
        PackingTemplate(
          id: 'tpl_hike',
          name: 'Mountain Hike & Camp',
          description: 'Trail layers, safety gear, shelter basics, and hydration essentials.',
          tripType: TripType.hiking,
          climate: ClimateType.mixed,
          isBuiltIn: true,
          items: const [
            PackingItem(id: 'th1', name: 'Hiking Boots', categoryId: 'shoes', isEssential: true, unitWeightGrams: 1120, source: 'template'),
            PackingItem(id: 'th2', name: 'Merino Hiking Socks', categoryId: 'clothing', quantity: 3, isEssential: true, unitWeightGrams: 75, source: 'template'),
            PackingItem(id: 'th3', name: 'Quick-Dry Hiking Pants', categoryId: 'clothing', quantity: 2, unitWeightGrams: 340, source: 'template'),
            PackingItem(id: 'th4', name: 'Moisture-Wicking Shirts', categoryId: 'clothing', quantity: 3, unitWeightGrams: 150, source: 'template'),
            PackingItem(id: 'th5', name: 'Fleece Mid-Layer', categoryId: 'clothing', unitWeightGrams: 420, source: 'template'),
            PackingItem(id: 'th6', name: 'Packable Rain Jacket', categoryId: 'clothing', isEssential: true, unitWeightGrams: 310, source: 'template'),
            PackingItem(id: 'th7', name: 'Headlamp + Spare Batteries', categoryId: 'electronics', isEssential: true, unitWeightGrams: 120, source: 'template'),
            PackingItem(id: 'th8', name: 'First-Aid & Blister Kit', categoryId: 'health', isEssential: true, unitWeightGrams: 160, source: 'template'),
            PackingItem(id: 'th9', name: 'Water Filter / Tablets', categoryId: 'health', unitWeightGrams: 85, source: 'template'),
            PackingItem(id: 'th10', name: 'Tent & Sleeping Bag', categoryId: 'gear', isEssential: true, unitWeightGrams: 3200, source: 'template'),
            PackingItem(id: 'th11', name: 'Trekking Poles', categoryId: 'gear', unitWeightGrams: 520, source: 'template'),
            PackingItem(id: 'th12', name: 'Trail Meals & Electrolyte Mix', categoryId: 'food', isEssential: true, unitWeightGrams: 720, source: 'template'),
          ],
        ),
        PackingTemplate(
          id: 'tpl_international',
          name: 'International Flight',
          description: 'Passport, universal adapter, comfort gear, and carry-on safety essentials.',
          tripType: TripType.international,
          climate: ClimateType.mixed,
          isBuiltIn: true,
          items: const [
            PackingItem(id: 'ti1', name: 'Passport & Visa Copies', categoryId: 'documents', isEssential: true, unitWeightGrams: 60, source: 'template'),
            PackingItem(id: 'ti2', name: 'Travel Insurance Policy', categoryId: 'documents', isEssential: true, unitWeightGrams: 15, source: 'template'),
            PackingItem(id: 'ti3', name: 'Local Currency & Backup Card', categoryId: 'documents', isEssential: true, unitWeightGrams: 90, source: 'template'),
            PackingItem(id: 'ti4', name: 'Universal Power Adapter', categoryId: 'electronics', isEssential: true, unitWeightGrams: 160, source: 'template'),
            PackingItem(id: 'ti5', name: 'Power Bank (Carry-On)', categoryId: 'electronics', isEssential: true, unitWeightGrams: 260, source: 'template'),
            PackingItem(id: 'ti6', name: 'Travel Pillow & Eye Mask', categoryId: 'accessories', unitWeightGrams: 290, source: 'template'),
            PackingItem(id: 'ti7', name: 'Clear 1L Liquids Bag', categoryId: 'toiletries', isEssential: true, unitWeightGrams: 35, source: 'template'),
            PackingItem(id: 'ti8', name: 'Compression Socks', categoryId: 'clothing', unitWeightGrams: 80, source: 'template'),
            PackingItem(id: 'ti9', name: 'Prescription Meds + Electrolytes', categoryId: 'health', isEssential: true, unitWeightGrams: 160, source: 'template'),
            PackingItem(id: 'ti10', name: 'TSA Luggage Lock', categoryId: 'gear', unitWeightGrams: 65, source: 'template'),
            PackingItem(id: 'ti11', name: 'Pocket Luggage Scale', categoryId: 'gear', unitWeightGrams: 105, source: 'template'),
            PackingItem(id: 'ti12', name: 'Packable Daypack', categoryId: 'gear', unitWeightGrams: 240, source: 'template'),
          ],
        ),
        PackingTemplate(
          id: 'tpl_family',
          name: 'Family Road Trip',
          description: 'Group essentials, snacks, emergency kit, and travel entertainment.',
          tripType: TripType.family,
          climate: ClimateType.mild,
          isBuiltIn: true,
          items: const [
            PackingItem(id: 'tf1', name: 'Vehicle Registration & Insurance', categoryId: 'documents', isEssential: true, unitWeightGrams: 30, source: 'template'),
            PackingItem(id: 'tf2', name: 'Roadside Emergency Kit', categoryId: 'gear', isEssential: true, unitWeightGrams: 1500, source: 'template'),
            PackingItem(id: 'tf3', name: 'Insulated Cooler Bag', categoryId: 'food', unitWeightGrams: 680, source: 'template'),
            PackingItem(id: 'tf4', name: 'Snacks & Reusable Bottles', categoryId: 'food', quantity: 4, unitWeightGrams: 250, source: 'template'),
            PackingItem(id: 'tf5', name: 'Car Phone Mount & Multi-Charger', categoryId: 'electronics', isEssential: true, unitWeightGrams: 180, source: 'template'),
            PackingItem(id: 'tf6', name: 'First-Aid Kit & Thermometer', categoryId: 'health', isEssential: true, unitWeightGrams: 190, source: 'template'),
            PackingItem(id: 'tf7', name: 'Wet Wipes & Pocket Tissues', categoryId: 'toiletries', quantity: 2, unitWeightGrams: 180, source: 'template'),
            PackingItem(id: 'tf8', name: 'Kids Activities / Games', categoryId: 'kids', unitWeightGrams: 320, source: 'template'),
            PackingItem(id: 'tf9', name: 'Comfort Blanket / Pillows', categoryId: 'kids', unitWeightGrams: 400, source: 'template'),
            PackingItem(id: 'tf10', name: 'Packing Cubes per Traveler', categoryId: 'gear', quantity: 4, unitWeightGrams: 140, source: 'template'),
          ],
        ),
      ];

  static const List<GuideSection> guideSections = [
    GuideSection(
      title: 'The 5-4-3-2-1 Rule',
      subtitle: 'Pack a full week in a single carry-on',
      tips: [
        'Choose 5 tops, 4 bottoms, 3 dresses/layers, 2 pairs of shoes, and 1 swimwear/specialty set.',
        'Pick one cohesive color palette so every top matches every bottom.',
        'Wear your bulkiest shoes and jacket on transit day to save bag weight.',
      ],
    ),
    GuideSection(
      title: 'Carry-On & Flight Security',
      subtitle: 'Avoid airport repacking and confiscated items',
      tips: [
        'Keep liquids in containers of 100 ml / 3.4 oz or less inside a single clear 1L pouch.',
        'Always place lithium power banks, spare batteries, and laptops in your carry-on or personal item.',
        'Pack one spare outfit, toothbrush, and all prescription medications in your personal item in case checked luggage is delayed.',
      ],
    ),
    GuideSection(
      title: 'Smart Weight Distribution',
      subtitle: 'Protect fragile gear and balance your load',
      tips: [
        'Place heavy items (shoes, toiletry bottles, chargers) near the wheels or close to your spine in backpacks.',
        'Roll soft knitwear and use compression packing cubes to eliminate wasted air pockets.',
        'Leave 10–15% empty space for souvenirs, snacks, and easy mid-trip repacking.',
      ],
    ),
    GuideSection(
      title: 'Offline Preparedness',
      subtitle: 'Stay ready when signal drops',
      tips: [
        'Save offline maps, hotel addresses, and ticket PDFs on your phone before departure.',
        'Export a PackSmart JSON backup periodically to keep a portable copy of your templates and trips.',
        'Keep a small paper card with emergency contacts and accommodation details in your wallet.',
      ],
    ),
    GuideSection(
      title: 'Multi-Week Trips & Laundry',
      subtitle: 'Travel lighter without running out of clothes',
      tips: [
        'Cap everyday clothing at your laundry cycle (typically 7 days) instead of packing for every single day.',
        'Pack lightweight travel laundry sheets and a collapsible laundry bag.',
        'Prefer quick-dry fabrics (merino wool, nylon, linen blends) that air-dry overnight.',
      ],
    ),
  ];
}
