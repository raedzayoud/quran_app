abstract interface class ReadingProgressRepository {
  Future<int?> loadLastPage();

  Future<void> saveLastPage(int page);
}
