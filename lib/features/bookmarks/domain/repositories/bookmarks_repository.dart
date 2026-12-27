import '../entities/bookmark.dart';
import '../entities/page_bookmark.dart';

abstract interface class BookmarksRepository {
  Stream<List<Bookmark>> watchBookmarks();

  Future<bool> isBookmarked(int surah, int ayah);

  Future<void> saveBookmark(int surah, int ayah, int page);

  Future<void> removeBookmark(int surah, int ayah);

  Stream<List<PageBookmark>> watchPageBookmarks();

  Future<bool> isPageBookmarked(int page);

  Future<void> savePageBookmark(int page);

  Future<void> removePageBookmark(int page);
}
