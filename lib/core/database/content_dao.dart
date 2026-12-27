import 'package:drift/drift.dart';

import 'content_database.dart';

part 'content_dao.g.dart';

@DriftAccessor(tables: [Surahs, Ayahs, Pages, PageAyahs])
class ContentDao extends DatabaseAccessor<ContentDatabase>
    with _$ContentDaoMixin {
  ContentDao(super.db);

  Future<List<SurahRow>> getAllSurahs() {
    return (select(
      surahs,
    )..orderBy([(row) => OrderingTerm.asc(row.number)])).get();
  }

  Future<SurahRow?> findSurah(int number) {
    return (select(
      surahs,
    )..where((row) => row.number.equals(number))).getSingleOrNull();
  }

  Future<AyahRow?> findAyah(int surahNumber, int ayahNumber) {
    return (select(ayahs)..where(
          (row) => row.surah.equals(surahNumber) & row.ayah.equals(ayahNumber),
        ))
        .getSingleOrNull();
  }

  Future<List<AyahRow>> searchAyahs(
    String normalizedQuery, {
    int limit = 100,
  }) async {
    final terms = normalizedQuery
        .trim()
        .split(RegExp(r'\s+'))
        .where((term) => term.isNotEmpty)
        .toList(growable: false);
    if (terms.isEmpty) return const [];

    var predicate = ayahs.textSearch.contains(terms.first);
    for (final term in terms.skip(1)) {
      predicate = predicate & ayahs.textSearch.contains(term);
    }

    return (select(ayahs)
          ..where((row) => predicate)
          ..orderBy([
            (row) => OrderingTerm.asc(row.surah),
            (row) => OrderingTerm.asc(row.ayah),
          ])
          ..limit(limit))
        .get();
  }

  Future<List<SurahRow>> getSurahsForPage(int pageNumber) {
    final query =
        select(surahs).join([
            innerJoin(pageAyahs, pageAyahs.surah.equalsExp(surahs.number)),
          ])
          ..where(pageAyahs.page.equals(pageNumber))
          ..groupBy([surahs.number])
          ..orderBy([OrderingTerm.asc(surahs.number)]);
    return query.map((row) => row.readTable(surahs)).get();
  }

  Future<List<PageAyahRow>> pagesForAyah(int surahNumber, int ayahNumber) {
    return (select(pageAyahs)
          ..where(
            (row) =>
                row.surah.equals(surahNumber) & row.ayah.equals(ayahNumber),
          )
          ..orderBy([(row) => OrderingTerm.asc(row.page)]))
        .get();
  }
}
