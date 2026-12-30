import '../core/app_constants.dart';

abstract final class AppFormatters {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String shortDate(DateTime date) {
    final local = date.toLocal();
    return '${_months[local.month - 1]} ${local.day}, ${local.year}';
  }

  static String dateRange(DateTime start, DateTime end) {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    if (s == e) return shortDate(s);
    if (s.year == e.year && s.month == e.month) {
      return '${_months[s.month - 1]} ${s.day}–${e.day}, ${s.year}';
    }
    if (s.year == e.year) {
      return '${_months[s.month - 1]} ${s.day} – ${_months[e.month - 1]} ${e.day}, ${s.year}';
    }
    return '${shortDate(s)} – ${shortDate(e)}';
  }

  static int tripDays(DateTime start, DateTime end) {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    final diff = e.difference(s).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  static String countdownLabel(DateTime start, DateTime end, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final t = DateTime(today.year, today.month, today.day);
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);

    if (t.isAfter(e)) {
      final ago = t.difference(e).inDays;
      return ago == 1 ? 'Ended yesterday' : 'Ended $ago days ago';
    }
    if (!t.isBefore(s) && !t.isAfter(e)) {
      final dayNum = t.difference(s).inDays + 1;
      return 'Ongoing · Day $dayNum';
    }
    final days = s.difference(t).inDays;
    if (days == 0) return 'Leaves today';
    if (days == 1) return 'Leaves tomorrow';
    return 'In $days days';
  }

  static String formatWeight(int grams, WeightUnit unit) {
    final safe = grams < 0 ? 0 : grams;
    if (unit == WeightUnit.imperial) {
      final oz = safe / 28.349523125;
      if (oz < 16) return '${oz.toStringAsFixed(oz < 10 ? 1 : 0)} oz';
      final lb = oz / 16.0;
      return '${lb.toStringAsFixed(2)} lb';
    }
    if (safe < 1000) return '$safe g';
    return '${(safe / 1000.0).toStringAsFixed(2)} kg';
  }

  static double gramsToDisplayUnit(int grams, WeightUnit unit) {
    if (unit == WeightUnit.imperial) {
      return grams / 28.349523125; // ounces for item entry
    }
    return grams.toDouble(); // grams for item entry
  }

  static int displayUnitToGrams(double value, WeightUnit unit) {
    if (value <= 0 || value.isNaN || value.isInfinite) return 0;
    if (unit == WeightUnit.imperial) {
      return (value * 28.349523125).round();
    }
    return value.round();
  }

  static double gramsToBagLimitDisplay(int grams, WeightUnit unit) {
    if (unit == WeightUnit.imperial) {
      return grams / 453.59237; // pounds for bag limits
    }
    return grams / 1000.0; // kilograms for bag limits
  }

  static int bagLimitDisplayToGrams(double value, WeightUnit unit) {
    if (value <= 0 || value.isNaN || value.isInfinite) return 0;
    if (unit == WeightUnit.imperial) {
      return (value * 453.59237).round();
    }
    return (value * 1000.0).round();
  }

  static String itemUnitSuffix(WeightUnit unit) => unit == WeightUnit.imperial ? 'oz' : 'g';
  static String bagLimitUnitSuffix(WeightUnit unit) => unit == WeightUnit.imperial ? 'lb' : 'kg';

  static String plural(int count, String singular, [String? pluralForm]) {
    final word = count == 1 ? singular : (pluralForm ?? '${singular}s');
    return '$count $word';
  }
}
