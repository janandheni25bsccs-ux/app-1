import 'dart:math';

/// Generates short unique identifiers and URL-safe booking slugs.
class IdUtils {
  const IdUtils._();

  static final Random _random = Random();

  static String id([String prefix = 'id']) {
    final String stamp =
        DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final String suffix = _random.nextInt(1 << 30).toRadixString(36);
    return '${prefix}_${stamp}_$suffix';
  }

  static String slug([int length = 8]) {
    const String chars = 'abcdefghjkmnpqrstuvwxyz23456789';
    return List<String>.generate(
      length,
      (_) => chars[_random.nextInt(chars.length)],
    ).join();
  }
}
