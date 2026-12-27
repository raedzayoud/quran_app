import '../../../../core/database/user_dao.dart';
import '../../domain/entities/bookmark.dart';
import '../../domain/entities/page_bookmark.dart';
import '../../domain/repositories/bookmarks_repository.dart';

class DriftBookmarksRepository implements BookmarksRepository {
  DriftBookmarksRepository(this._dao);

  final UserDao _dao;

  @override
  Stream<List<Bookmark>> watchBookmarks() {
    return _dao.watchBookmarks().map(
      (rows) => rows
          .map(
            (row) => Bookmark(
              surah: row.surah,
              ayah: row.ayah,
              page: row.page,
              createdAt: row.createdAt,
            ),
          )
          .toList(growable: false),
    );
  }

  @override
  Future<bool> isBookmarked(int surah, int ayah) async {
    return await _dao.findBookmark(surah, ayah) != null;
  }

  @override
  Future<void> saveBookmark(int surah, int ayah, int page) {
    return _dao.saveBookmark(surah, ayah, page);
  }

  @override
  Future<void> removeBookmark(int surah, int ayah) {
    return _dao.deleteBookmark(surah, ayah);
  }

  @override
  Stream<List<PageBookmark>> watchPageBookmarks() {
    return _dao.watchPageBookmarks().map(
      (rows) => rows
          .map((row) => PageBookmark(page: row.page, createdAt: row.createdAt))
          .toList(growable: false),
    );
  }

  @override
  Future<bool> isPageBookmarked(int page) async {
    return await _dao.findPageBookmark(page) != null;
  }

  @override
  Future<void> savePageBookmark(int page) {
    return _dao.savePageBookmark(page);
  }

  @override
  Future<void> removePageBookmark(int page) {
    return _dao.deletePageBookmark(page);
  }
}
