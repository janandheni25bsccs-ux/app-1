import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../models/user_preferences.dart';
import '../services/storage_service.dart';

/// Persists user scheduling preferences and theme mode.
class PreferencesRepository {
  PreferencesRepository(this._storage);

  final StorageService _storage;

  UserPreferences _preferences = const UserPreferences();

  UserPreferences get preferences => _preferences;
  ThemeMode get themeMode => _preferences.themeMode;

  Future<void> load() async {
    final Map<String, dynamic>? json =
        await _storage.readMap(AppConstants.keyPreferences);
    if (json != null) {
      _preferences = UserPreferences.fromJson(json);
    }
    final String? themeName =
        await _storage.readString(AppConstants.keyThemeMode);
    if (themeName != null) {
      for (final ThemeMode mode in ThemeMode.values) {
        if (mode.name == themeName) {
          _preferences = _preferences.copyWith(themeMode: mode);
          break;
        }
      }
    }
  }

  Future<void> save(UserPreferences preferences) async {
    _preferences = preferences;
    await _storage.writeMap(
      AppConstants.keyPreferences,
      preferences.toJson(),
    );
    await _storage.writeString(
      AppConstants.keyThemeMode,
      preferences.themeMode.name,
    );
  }

  Future<bool> isSeeded() async =>
      await _storage.readString(AppConstants.keySeeded) == 'true';

  Future<void> markSeeded() =>
      _storage.writeString(AppConstants.keySeeded, 'true');

  Future<void> clearSeeded() => _storage.remove(AppConstants.keySeeded);
}
