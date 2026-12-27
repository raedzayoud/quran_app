class Note {
  const Note({
    required this.surah,
    required this.ayah,
    required this.page,
    required this.body,
    required this.updatedAt,
  });

  final int surah;
  final int ayah;
  final int page;
  final String body;
  final DateTime updatedAt;
}
