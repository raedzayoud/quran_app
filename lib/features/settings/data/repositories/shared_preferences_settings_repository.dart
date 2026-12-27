import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/reader_preferences.dart';
import '../../domain/repositories/settings_repository.dart';

class SharedPreferencesSettingsRepository implements SettingsRepository {
  SharedPreferencesSettingsRepository(this._preferences);

  static const String _editionKey = 'reader_edition';
  static const String _tajweedKey = 'reader_tajweed';
  static const String _themeKey = 'reader_theme';
  static const String _welcomeSeenKey = 'welcome_seen';

  final SharedPreferences _preferences;

  @override
  Future<ReaderPreferences> load() async {
    return ReaderPreferences(
      edition: _enumByName(
        MushafEdition.values,
        _preferences.getString(_editionKey),
        MushafEdition.classic,
      ),
      tajweedEnabled: _preferences.getBool(_tajweedKey) ?? false,
      theme: _enumByName(
        ReaderThemeChoice.values,
        _preferences.getString(_themeKey),
        ReaderThemeChoice.sepia,
      ),
    );
  }

  @override
  Future<void> save(ReaderPreferences preferences) async {
    final savedEdition = await _preferences.setString(
      _editionKey,
      preferences.edition.name,
    );
    final savedTajweed = await _preferences.setBool(
      _tajweedKey,
      preferences.tajweedEnabled,
    );
    final savedTheme = await _preferences.setString(
      _themeKey,
      preferences.theme.name,
    );
    if (!savedEdition || !savedTajweed || !savedTheme) {
      throw StateError('Could not persist reader preferences.');
    }
  }

  @override
  Future<bool> hasSeenWelcome() async {
    return _preferences.getBool(_welcomeSeenKey) ?? false;
  }

  @override
  Future<void> markWelcomeSeen() async {
    final saved = await _preferences.setBool(_welcomeSeenKey, true);
    if (!saved) {
      throw StateError('Could not persist welcome state.');
    }
  }

  T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }
}
