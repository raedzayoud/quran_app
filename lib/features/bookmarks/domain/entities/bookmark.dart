class Bookmark {
  const Bookmark({
    required this.surah,
    required this.ayah,
    required this.page,
    required this.createdAt,
  });

  final int surah;
  final int ayah;
  final int page;
  final DateTime createdAt;
}
