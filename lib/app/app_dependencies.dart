import '../core/database/app_database.dart';
import '../core/database/content_dao.dart';
import '../core/database/content_database.dart';
import '../core/database/user_dao.dart';
import '../features/athkar/data/muslim_data_athkar_repository.dart';
import '../features/athkar/domain/repositories/athkar_repository.dart';
import '../features/bookmarks/data/repositories/drift_bookmarks_repository.dart';
import '../features/bookmarks/domain/repositories/bookmarks_repository.dart';
import '../features/notes/data/repositories/drift_notes_repository.dart';
import '../features/notes/domain/repositories/notes_repository.dart';
import '../features/quran/data/repositories/drift_quran_repository.dart';
import '../features/quran/domain/repositories/quran_repository.dart';
import '../features/prayer_times/data/repositories/shared_preferences_prayer_settings_repository.dart';
import '../features/prayer_times/domain/repositories/prayer_settings_repository.dart';
import '../features/reading_progress/data/repositories/drift_reading_progress_repository.dart';
import '../features/reading_progress/domain/repositories/reading_progress_repository.dart';
import '../features/settings/data/repositories/shared_preferences_settings_repository.dart';
import '../features/settings/domain/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppDependencies {
  AppDependencies({
    required this.quranRepository,
    required this.athkarRepository,
    required this.bookmarksRepository,
    required this.notesRepository,
    required this.readingProgressRepository,
    required this.settingsRepository,
    this.prayerSettingsRepository,
    Future<void> Function()? onDispose,
  }) : _onDispose = onDispose;

  final QuranRepository quranRepository;
  final AthkarRepository athkarRepository;
  final BookmarksRepository bookmarksRepository;
  final NotesRepository notesRepository;
  final ReadingProgressRepository readingProgressRepository;
  final SettingsRepository settingsRepository;
  final PrayerSettingsRepository? prayerSettingsRepository;
  final Future<void> Function()? _onDispose;
  bool _disposed = false;

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _onDispose?.call();
  }

  static Future<AppDependencies> create() async {
    final contentDatabase = await ContentDatabase.openBundled();
    try {
      final appDatabase = AppDatabase.open();
      final contentDao = ContentDao(contentDatabase);
      final userDao = UserDao(appDatabase);
      final preferences = await SharedPreferences.getInstance();

      return AppDependencies(
        quranRepository: DriftQuranRepository(contentDao),
        athkarRepository: MuslimDataAthkarRepository(),
        bookmarksRepository: DriftBookmarksRepository(userDao),
        notesRepository: DriftNotesRepository(userDao),
        readingProgressRepository: DriftReadingProgressRepository(userDao),
        settingsRepository: SharedPreferencesSettingsRepository(preferences),
        prayerSettingsRepository:
            SharedPreferencesPrayerSettingsRepository(preferences),
        onDispose: () async {
          try {
            await appDatabase.close();
          } finally {
            await contentDatabase.close();
          }
        },
      );
    } catch (error) {
      await contentDatabase.close();
      rethrow;
    }
  }
}
