import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/prayer_settings.dart';
import '../../domain/entities/prayer_time.dart';
import '../../domain/repositories/prayer_settings_repository.dart';

class SharedPreferencesPrayerSettingsRepository
    implements PrayerSettingsRepository {
  SharedPreferencesPrayerSettingsRepository(this._preferences);

  static const _prefix = 'prayer_';

  final SharedPreferences _preferences;

  @override
  Future<PrayerSettings> load() async {
    const defaults = PrayerSettings();
    final latitude = _preferences.getDouble('${_prefix}latitude');
    final longitude = _preferences.getDouble('${_prefix}longitude');
    final hasCoordinates =
        latitude != null &&
        longitude != null &&
        latitude.isFinite &&
        longitude.isFinite &&
        latitude.abs() <= 90 &&
        longitude.abs() <= 180;

    return PrayerSettings(
      locationMode: _enumByName(
        PrayerLocationMode.values,
        _preferences.getString('${_prefix}location_mode'),
        defaults.locationMode,
      ),
      cityId: _preferences.getString('${_prefix}city_id') ?? defaults.cityId,
      locationLabel:
          _preferences.getString('${_prefix}location_label') ??
          defaults.locationLabel,
      latitude: hasCoordinates ? latitude : defaults.latitude,
      longitude: hasCoordinates ? longitude : defaults.longitude,
      method: _enumByName(
        PrayerCalculationMethod.values,
        _preferences.getString('${_prefix}method'),
        defaults.method,
      ),
      notificationsEnabled:
          _preferences.getBool('${_prefix}notifications_enabled') ??
          defaults.notificationsEnabled,
      fajrNotification:
          _preferences.getBool('${_prefix}fajr_notification') ??
          defaults.fajrNotification,
      dhuhrNotification:
          _preferences.getBool('${_prefix}dhuhr_notification') ??
          defaults.dhuhrNotification,
      asrNotification:
          _preferences.getBool('${_prefix}asr_notification') ??
          defaults.asrNotification,
      maghribNotification:
          _preferences.getBool('${_prefix}maghrib_notification') ??
          defaults.maghribNotification,
      ishaNotification:
          _preferences.getBool('${_prefix}isha_notification') ??
          defaults.ishaNotification,
      prePrayerReminderEnabled:
          _preferences.getBool('${_prefix}pre_prayer_reminder') ??
          defaults.prePrayerReminderEnabled,
    );
  }

  @override
  Future<void> save(PrayerSettings settings) async {
    final results = <bool>[
      await _preferences.setString(
        '${_prefix}location_mode',
        settings.locationMode.name,
      ),
      await _preferences.setString('${_prefix}city_id', settings.cityId),
      await _preferences.setString(
        '${_prefix}location_label',
        settings.locationLabel,
      ),
      await _preferences.setDouble('${_prefix}latitude', settings.latitude),
      await _preferences.setDouble('${_prefix}longitude', settings.longitude),
      await _preferences.setString('${_prefix}method', settings.method.name),
      await _preferences.setBool(
        '${_prefix}notifications_enabled',
        settings.notificationsEnabled,
      ),
      await _preferences.setBool(
        '${_prefix}fajr_notification',
        settings.fajrNotification,
      ),
      await _preferences.setBool(
        '${_prefix}dhuhr_notification',
        settings.dhuhrNotification,
      ),
      await _preferences.setBool(
        '${_prefix}asr_notification',
        settings.asrNotification,
      ),
      await _preferences.setBool(
        '${_prefix}maghrib_notification',
        settings.maghribNotification,
      ),
      await _preferences.setBool(
        '${_prefix}isha_notification',
        settings.ishaNotification,
      ),
      await _preferences.setBool(
        '${_prefix}pre_prayer_reminder',
        settings.prePrayerReminderEnabled,
      ),
    ];
    if (results.any((saved) => !saved)) {
      throw StateError('Could not persist prayer settings.');
    }
  }

  T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }
}
