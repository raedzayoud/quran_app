import 'package:drift/drift.dart';

import 'app_database.dart';

part 'user_dao.g.dart';

@DriftAccessor(
  tables: [Bookmarks, PageBookmarks, Notes, ReadingProgress],
)
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  UserDao(super.db);

  Future<Bookmark?> findBookmark(int surahNumber, int ayahNumber) {
    return (select(bookmarks)..where(
          (row) => row.surah.equals(surahNumber) & row.ayah.equals(ayahNumber),
        ))
        .getSingleOrNull();
  }

  Future<void> saveBookmark(int surahNumber, int ayahNumber, int pageNumber) {
    return into(bookmarks).insertOnConflictUpdate(
      BookmarksCompanion.insert(
        surah: surahNumber,
        ayah: ayahNumber,
        page: pageNumber,
        createdAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteBookmark(int surahNumber, int ayahNumber) {
    return (delete(bookmarks)..where(
          (row) => row.surah.equals(surahNumber) & row.ayah.equals(ayahNumber),
        ))
        .go();
  }

  Stream<List<Bookmark>> watchBookmarks() {
    return (select(
      bookmarks,
    )..orderBy([(row) => OrderingTerm.desc(row.createdAt)])).watch();
  }

  Future<PageBookmarkRow?> findPageBookmark(int pageNumber) {
    return (select(
      pageBookmarks,
    )..where((row) => row.page.equals(pageNumber))).getSingleOrNull();
  }

  Future<void> savePageBookmark(int pageNumber) {
    return into(pageBookmarks).insertOnConflictUpdate(
      PageBookmarksCompanion.insert(
        page: Value(pageNumber),
        createdAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deletePageBookmark(int pageNumber) {
    return (delete(
      pageBookmarks,
    )..where((row) => row.page.equals(pageNumber))).go();
  }

  Stream<List<PageBookmarkRow>> watchPageBookmarks() {
    return (select(
      pageBookmarks,
    )..orderBy([(row) => OrderingTerm.desc(row.createdAt)])).watch();
  }

  Future<Note?> findNote(int surahNumber, int ayahNumber) {
    return (select(notes)..where(
          (row) => row.surah.equals(surahNumber) & row.ayah.equals(ayahNumber),
        ))
        .getSingleOrNull();
  }

  Future<void> saveNote(
    int surahNumber,
    int ayahNumber,
    int pageNumber,
    String body,
  ) {
    return into(notes).insertOnConflictUpdate(
      NotesCompanion.insert(
        surah: surahNumber,
        ayah: ayahNumber,
        page: pageNumber,
        body: body,
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteNote(int surahNumber, int ayahNumber) {
    return (delete(notes)..where(
          (row) => row.surah.equals(surahNumber) & row.ayah.equals(ayahNumber),
        ))
        .go();
  }

  Stream<List<Note>> watchNotes() {
    return (select(
      notes,
    )..orderBy([(row) => OrderingTerm.desc(row.updatedAt)])).watch();
  }

  Future<int?> readLastPage() async {
    final row = await (select(
      readingProgress,
    )..where((row) => row.id.equals(1))).getSingleOrNull();
    return row?.page;
  }

  Future<void> saveLastPage(int pageNumber) {
    return into(readingProgress).insertOnConflictUpdate(
      ReadingProgressCompanion.insert(
        id: const Value(1),
        page: pageNumber,
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}
