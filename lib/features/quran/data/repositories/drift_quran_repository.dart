import 'package:quran_with_tafsir/quran_with_tafsir.dart';

import '../../../../core/database/content_dao.dart';
import '../../../../core/database/content_database.dart';
import '../../../../core/utils/search_normalizer.dart';
import '../../domain/entities/quran_entities.dart';
import '../../domain/repositories/quran_repository.dart';

class DriftQuranRepository implements QuranRepository {
  DriftQuranRepository(this._dao);

  final ContentDao _dao;

  @override
  Future<List<SurahInfo>> listSurahs() async {
    final rows = await _dao.getAllSurahs();
    return rows.map(_toSurah).toList(growable: false);
  }

  @override
  Future<SurahInfo?> findSurah(int number) async {
    final row = await _dao.findSurah(number);
    return row == null ? null : _toSurah(row);
  }

  @override
  Future<AyahInfo?> findAyah(int surah, int ayah) async {
    final row = await _dao.findAyah(surah, ayah);
    return row == null ? null : _toAyah(row);
  }

  @override
  Future<List<AyahInfo>> searchAyahs(String query, {int limit = 100}) async {
    final normalized = normalizeArabicSearch(query);
    if (normalized.isEmpty) return const [];
    final rows = await _dao.searchAyahs(normalized, limit: limit);
    return rows.map(_toAyah).toList(growable: false);
  }

  @override
  Future<List<int>> pagesForAyah(int surah, int ayah) async {
    final rows = await _dao.pagesForAyah(surah, ayah);
    return rows.map((row) => row.page).toList(growable: false);
  }

  @override
  Future<List<SurahInfo>> surahsForPage(int page) async {
    final rows = await _dao.getSurahsForPage(page);
    return rows.map(_toSurah).toList(growable: false);
  }

  @override
  Future<String?> tafsirForAyah(int surah, int ayah) async {
    if (surah < 1 || surah > 114 || ayah < 1) return null;
    return QuranService.instance.getTafsir(surah)[ayah];
  }

  SurahInfo _toSurah(SurahRow row) {
    return SurahInfo(
      number: row.number,
      nameArabic: row.nameArabic,
      firstPage: row.firstPage,
      ayahCount: row.ayahCount,
    );
  }

  AyahInfo _toAyah(AyahRow row) {
    return AyahInfo(
      surah: row.surah,
      ayah: row.ayah,
      textUthmani: row.textUthmani,
      firstPage: row.firstPage,
    );
  }
}
