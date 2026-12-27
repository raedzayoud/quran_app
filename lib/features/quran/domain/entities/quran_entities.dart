class SurahInfo {
  const SurahInfo({
    required this.number,
    required this.nameArabic,
    required this.firstPage,
    required this.ayahCount,
  });

  final int number;
  final String nameArabic;
  final int firstPage;
  final int ayahCount;
}

class AyahInfo {
  const AyahInfo({
    required this.surah,
    required this.ayah,
    required this.textUthmani,
    required this.firstPage,
  });

  final int surah;
  final int ayah;
  final String textUthmani;
  final int firstPage;
}

class AyahRef {
  const AyahRef(this.surah, this.ayah);

  final int surah;
  final int ayah;

  @override
  bool operator ==(Object other) {
    return other is AyahRef && other.surah == surah && other.ayah == ayah;
  }

  @override
  int get hashCode => Object.hash(surah, ayah);
}

class AyahLocation {
  const AyahLocation({required this.ayah, required this.pages});

  final AyahInfo ayah;
  final List<int> pages;
}
