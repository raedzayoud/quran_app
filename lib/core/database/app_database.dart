import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DataClassName('Bookmark')
@TableIndex(name: 'bookmarks_created_at', columns: {#createdAt})
class Bookmarks extends Table {
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();
  IntColumn get page => integer()();
  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {surah, ayah};
}

@DataClassName('PageBookmarkRow')
@TableIndex(name: 'page_bookmarks_created_at', columns: {#createdAt})
class PageBookmarks extends Table {
  IntColumn get page => integer()();
  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {page};
}

@DataClassName('Note')
@TableIndex(name: 'notes_updated_at', columns: {#updatedAt})
class Notes extends Table {
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();
  IntColumn get page => integer()();
  TextColumn get body => text()();
  DateTimeColumn get updatedAt =>
      dateTime().named('updated_at').withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {surah, ayah};
}

@DataClassName('ReadingProgressEntry')
class ReadingProgress extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get page => integer()();
  DateTimeColumn get updatedAt =>
      dateTime().named('updated_at').withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
@DriftDatabase(tables: [Bookmarks, PageBookmarks, Notes, ReadingProgress])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'quran_user'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(pageBookmarks);
        await m.createIndex(pageBookmarksCreatedAt);
      }
      if (from == 3) {
        await customStatement('DROP TABLE IF EXISTS reading_logs');
        await customStatement('DROP TABLE IF EXISTS reading_goals');
      }
    },
  );
}