import 'dart:math';

/// Generates collision-resistant offline identifiers without external packages.
abstract final class IdGenerator {
  static final Random _random = Random();
  static int _counter = 0;

  static String next([String prefix = 'id']) {
    _counter = (_counter + 1) & 0xFFFF;
    final micros = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final seq = _counter.toRadixString(36);
    final rand = _random.nextInt(0xFFFFFF).toRadixString(36).padLeft(4, '0');
    return '${prefix}_${micros}_${seq}_$rand';
  }
}
