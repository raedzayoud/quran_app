import '../entities/prayer_settings.dart';

abstract interface class PrayerSettingsRepository {
  Future<PrayerSettings> load();

  Future<void> save(PrayerSettings settings);
}
