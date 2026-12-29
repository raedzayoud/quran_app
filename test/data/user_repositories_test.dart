import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/database/app_database.dart'
    hide Bookmark, PageBookmarkRow;
import 'package:quran/core/database/user_dao.dart';
import 'package:quran/features/bookmarks/data/repositories/drift_bookmarks_repository.dart';
import 'package:quran/features/bookmarks/domain/entities/bookmark.dart';
import 'package:quran/features/bookmarks/domain/entities/page_bookmark.dart';
import 'package:quran/features/bookmarks/domain/repositories/bookmarks_repository.dart';
import 'package:quran/features/notes/data/repositories/drift_notes_repository.dart';
import 'package:quran/features/notes/domain/repositories/notes_repository.dart';
import 'package:quran/features/reading_progress/data/repositories/drift_reading_progress_repository.dart';
import 'package:quran/features/reading_progress/domain/repositories/reading_progress_repository.dart';
import 'package:quran/features/settings/data/repositories/shared_preferences_settings_repository.dart';
import 'package:quran/features/settings/domain/entities/reader_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('user repositories', () {
    late AppDatabase database;
    late UserDao dao;
    late BookmarksRepository bookmarks;
    late NotesRepository notes;
    late ReadingProgressRepository progress;

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
      dao = UserDao(database);
      bookmarks = DriftBookmarksRepository(dao);
      notes = DriftNotesRepository(dao);
      progress = DriftReadingProgressRepository(dao);
    });

    tearDown(() => database.close());

    test('bookmarks persist, toggle, and stream ordered entries', () async {
      expect(await bookmarks.isBookmarked(1, 1), isFalse);

      final seen = <List<Bookmark>>[];
      final subscription = bookmarks.watchBookmarks().listen(seen.add);
      await pumpEventQueue();
      expect(seen.last, isEmpty);

      await bookmarks.saveBookmark(1, 1, 1);
      await pumpEventQueue();
      expect(seen.last, hasLength(1));

      await bookmarks.saveBookmark(1, 1, 2);
      await pumpEventQueue();
      expect(seen.last, hasLength(1));
      expect(seen.last.single.page, 2);
      expect(await bookmarks.isBookmarked(1, 1), isTrue);

      await bookmarks.saveBookmark(2, 1, 2);
      await pumpEventQueue();
      expect(seen.last, hasLength(2));

      await bookmarks.removeBookmark(1, 1);
      await pumpEventQueue();
      expect(seen.last, hasLength(1));
      expect(seen.last.single.surah, 2);
      expect(await bookmarks.isBookmarked(1, 1), isFalse);

      await subscription.cancel();
    });

    test('page bookmarks persist, toggle, and stream', () async {
      final seen = <List<PageBookmark>>[];
      final subscription = bookmarks.watchPageBookmarks().listen(seen.add);
      await pumpEventQueue();
      expect(seen.last, isEmpty);
      expect(await bookmarks.isPageBookmarked(42), isFalse);

      await bookmarks.savePageBookmark(42);
      await pumpEventQueue();
      expect(await bookmarks.isPageBookmarked(42), isTrue);
      expect(seen.last.single.page, 42);

      await bookmarks.removePageBookmark(42);
      await pumpEventQueue();
      expect(await bookmarks.isPageBookmarked(42), isFalse);
      expect(seen.last, isEmpty);

      await subscription.cancel();
    });

    test('notes persist, update, and delete', () async {
      expect(await notes.findNote(1, 1), isNull);
      await notes.saveNote(1, 1, 1, 'أول ملاحظة');
      expect((await notes.findNote(1, 1))?.body, 'أول ملاحظة');

      await notes.saveNote(1, 1, 3, 'ملاحظة محدثة');
      final updated = await notes.findNote(1, 1);
      expect(updated?.body, 'ملاحظة محدثة');
      expect(updated?.page, 3);

      expect((await notes.watchNotes().first).single.body, 'ملاحظة محدثة');
      await notes.deleteNote(1, 1);
      expect(await notes.findNote(1, 1), isNull);
    });

    test('reading progress is a single persisted row', () async {
      expect(await progress.loadLastPage(), isNull);
      await progress.saveLastPage(42);
      expect(await progress.loadLastPage(), 42);
      await progress.saveLastPage(604);
      expect(await progress.loadLastPage(), 604);
    });

    test('upgrading version 1 keeps existing user data', () async {
      final oldDatabase = NativeDatabase.memory(
        setup: (db) {
          db.execute('''
            CREATE TABLE bookmarks (
              surah INTEGER NOT NULL,
              ayah INTEGER NOT NULL,
              page INTEGER NOT NULL,
              created_at INTEGER NOT NULL,
              PRIMARY KEY (surah, ayah)
            )
          ''');
          db.execute('''
            CREATE TABLE notes (
              surah INTEGER NOT NULL,
              ayah INTEGER NOT NULL,
              page INTEGER NOT NULL,
              body TEXT NOT NULL,
              updated_at INTEGER NOT NULL,
              PRIMARY KEY (surah, ayah)
            )
          ''');
          db.execute('''
            CREATE TABLE reading_progress (
              id INTEGER NOT NULL DEFAULT 1,
              page INTEGER NOT NULL,
              updated_at INTEGER NOT NULL,
              PRIMARY KEY (id)
            )
          ''');
          db.execute('INSERT INTO bookmarks VALUES (2, 255, 42, 1700000000)');
          db.execute(
            "INSERT INTO notes VALUES (2, 255, 42, 'آية الكرسي', 1700000000)",
          );
          db.execute('INSERT INTO reading_progress VALUES (1, 42, 1700000000)');
          db.execute('PRAGMA user_version = 1');
        },
      );
      await database.close();
      final upgraded = AppDatabase(oldDatabase);
      database = upgraded;

      final upgradedBookmarks = DriftBookmarksRepository(UserDao(upgraded));
      final upgradedNotes = DriftNotesRepository(UserDao(upgraded));
      final upgradedProgress = DriftReadingProgressRepository(
        UserDao(upgraded),
      );

      final savedBookmarks = await upgradedBookmarks.watchBookmarks().first;
      expect(savedBookmarks.single.page, 42);
      expect(savedBookmarks.single.surah, 2);
      expect((await upgradedNotes.findNote(2, 255))?.body, 'آية الكرسي');
      expect(await upgradedProgress.loadLastPage(), 42);

      await upgradedBookmarks.savePageBookmark(7);
      expect(await upgradedBookmarks.isPageBookmarked(7), isTrue);
    });

    test('upgrading version 3 drops tracker tables and keeps user data', () async {
      final oldDatabase = NativeDatabase.memory(
        setup: (db) {
          db.execute('''
            CREATE TABLE bookmarks (
              surah INTEGER NOT NULL,
              ayah INTEGER NOT NULL,
              page INTEGER NOT NULL,
              created_at INTEGER NOT NULL,
              PRIMARY KEY (surah, ayah)
            )
          ''');
          db.execute('''
            CREATE TABLE page_bookmarks (
              page INTEGER NOT NULL,
              created_at INTEGER NOT NULL,
              PRIMARY KEY (page)
            )
          ''');
          db.execute('''
            CREATE TABLE notes (
              surah INTEGER NOT NULL,
              ayah INTEGER NOT NULL,
              page INTEGER NOT NULL,
              body TEXT NOT NULL,
              updated_at INTEGER NOT NULL,
              PRIMARY KEY (surah, ayah)
            )
          ''');
          db.execute('''
            CREATE TABLE reading_progress (
              id INTEGER NOT NULL DEFAULT 1,
              page INTEGER NOT NULL,
              updated_at INTEGER NOT NULL,
              PRIMARY KEY (id)
            )
          ''');
          db.execute('''
            CREATE TABLE reading_logs (
              date_key TEXT NOT NULL,
              pages INTEGER NOT NULL,
              updated_at INTEGER NOT NULL,
              PRIMARY KEY (date_key)
            )
          ''');
          db.execute('''
            CREATE TABLE reading_goals (
              id INTEGER NOT NULL DEFAULT 1,
              daily_goal_pages INTEGER NOT NULL,
              updated_at INTEGER NOT NULL,
              PRIMARY KEY (id)
            )
          ''');
          db.execute('INSERT INTO bookmarks VALUES (2, 255, 42, 1700000000)');
          db.execute('INSERT INTO page_bookmarks VALUES (7, 1700000001)');
          db.execute(
            "INSERT INTO notes VALUES (2, 255, 42, 'آية الكرسي', 1700000000)",
          );
          db.execute('INSERT INTO reading_progress VALUES (1, 42, 1700000000)');
          db.execute("INSERT INTO reading_logs VALUES ('2026-12-27', 3, 1700000000)");
          db.execute('INSERT INTO reading_goals VALUES (1, 5, 1700000000)');
          db.execute('PRAGMA user_version = 3');
        },
      );
      await database.close();
      final upgraded = AppDatabase(oldDatabase);
      database = upgraded;

      final upgradedBookmarks = DriftBookmarksRepository(UserDao(upgraded));
      final upgradedNotes = DriftNotesRepository(UserDao(upgraded));
      final upgradedProgress = DriftReadingProgressRepository(
        UserDao(upgraded),
      );

      final savedBookmarks = await upgradedBookmarks.watchBookmarks().first;
      expect(savedBookmarks.single.page, 42);
      expect(savedBookmarks.single.surah, 2);
      expect(
        (await upgradedBookmarks.watchPageBookmarks().first).single.page,
        7,
      );
      expect((await upgradedNotes.findNote(2, 255))?.body, 'آية الكرسي');
      expect(await upgradedProgress.loadLastPage(), 42);

      final trackerTables = await upgraded
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name IN ('reading_logs', 'reading_goals')",
          )
          .get();
      expect(trackerTables, isEmpty);

      await upgradedBookmarks.savePageBookmark(8);
      expect(await upgradedBookmarks.isPageBookmarked(8), isTrue);
      await upgradedProgress.saveLastPage(43);
      expect(await upgradedProgress.loadLastPage(), 43);
    });
  });

  group('SharedPreferencesSettingsRepository', () {
    test('loads defaults and persists preferences', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final repository = SharedPreferencesSettingsRepository(preferences);

      final defaults = await repository.load();
      expect(defaults.edition, MushafEdition.classic);
      expect(defaults.tajweedEnabled, isFalse);
      expect(defaults.theme, ReaderThemeChoice.sepia);

      const changed = ReaderPreferences(
        edition: MushafEdition.modern,
        tajweedEnabled: true,
        theme: ReaderThemeChoice.dark,
      );
      await repository.save(changed);

      final reloaded = await SharedPreferencesSettingsRepository(
        preferences,
      ).load();
      expect(reloaded.edition, MushafEdition.modern);
      expect(reloaded.tajweedEnabled, isTrue);
      expect(reloaded.theme, ReaderThemeChoice.dark);
    });

    test('falls back on invalid stored enum names', () async {
      SharedPreferences.setMockInitialValues({
        'reader_edition': 'unknown',
        'reader_theme': 'unknown',
      });
      final repository = SharedPreferencesSettingsRepository(
        await SharedPreferences.getInstance(),
      );

      final loaded = await repository.load();
      expect(loaded.edition, MushafEdition.classic);
      expect(loaded.theme, ReaderThemeChoice.sepia);
    });

    test('persists that the welcome page has been seen', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final repository = SharedPreferencesSettingsRepository(preferences);

      expect(await repository.hasSeenWelcome(), isFalse);
      await repository.markWelcomeSeen();
      expect(await repository.hasSeenWelcome(), isTrue);
    });
  });
}
