import '../entities/quran_entities.dart';

abstract interface class QuranRepository {
  Future<List<SurahInfo>> listSurahs();

  Future<SurahInfo?> findSurah(int number);

  Future<AyahInfo?> findAyah(int surah, int ayah);

  Future<List<AyahInfo>> searchAyahs(String query, {int limit = 100});

  Future<List<int>> pagesForAyah(int surah, int ayah);

  Future<List<SurahInfo>> surahsForPage(int page);

  Future<String?> tafsirForAyah(int surah, int ayah);
}
