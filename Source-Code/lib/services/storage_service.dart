import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Offline-first key/value persistence backed by [SharedPreferences].
///
/// Pass an in-memory [store] for tests; otherwise uses platform preferences
/// (localStorage on Web, SharedPreferences on Android).
class StorageService {
  StorageService({this.store});

  final Map<String, String>? store;

  Future<String?> readString(String key) async {
    if (store != null) return store![key];
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<void> writeString(String key, String value) async {
    if (store != null) {
      store![key] = value;
      return;
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<void> remove(String key) async {
    if (store != null) {
      store!.remove(key);
      return;
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  Future<List<Map<String, dynamic>>> readList(String key) async {
    final String? raw = await readString(key);
    if (raw == null || raw.isEmpty) return const <Map<String, dynamic>>[];
    final dynamic decoded = jsonDecode(raw);
    if (decoded is! List) return const <Map<String, dynamic>>[];
    return decoded
        .whereType<Map<String, dynamic>>()
        .toList(growable: false);
  }

  Future<Map<String, dynamic>?> readMap(String key) async {
    final String? raw = await readString(key);
    if (raw == null || raw.isEmpty) return null;
    final dynamic decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  Future<void> writeList(
    String key,
    List<Map<String, dynamic>> items,
  ) =>
      writeString(key, jsonEncode(items));

  Future<void> writeMap(String key, Map<String, dynamic> value) =>
      writeString(key, jsonEncode(value));
}
