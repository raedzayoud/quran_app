import '../entities/reader_preferences.dart';

abstract interface class SettingsRepository {
  Future<ReaderPreferences> load();

  Future<void> save(ReaderPreferences preferences);

  Future<bool> hasSeenWelcome();

  Future<void> markWelcomeSeen();
}
