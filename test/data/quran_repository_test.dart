import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_with_tafsir/quran_with_tafsir.dart';
import 'package:quran/core/database/content_dao.dart';
import 'package:quran/core/database/content_database.dart';
import 'package:quran/features/quran/data/repositories/drift_quran_repository.dart';
import 'package:quran/features/quran/domain/repositories/quran_repository.dart';

void main() {
  late ContentDatabase database;
  late QuranRepository repository;

  setUp(() async {
    database = ContentDatabase(NativeDatabase.memory());
    repository = DriftQuranRepository(ContentDao(database));

    await database.batch((batch) {
      batch.insertAll(database.surahs, [
        const SurahsCompanion(
          number: Value(1),
          nameArabic: Value('الفَاتِحَةِ'),
          firstPage: Value(1),
          ayahCount: Value(7),
        ),
        const SurahsCompanion(
          number: Value(2),
          nameArabic: Value('البَقَرَةِ'),
          firstPage: Value(2),
          ayahCount: Value(2),
        ),
      ]);
      batch.insertAll(database.ayahs, [
        const AyahsCompanion(
          surah: Value(1),
          ayah: Value(1),
          textUthmani: Value('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'),
          textSearch: Value('بسم الله الرحمن الرحيم'),
          firstPage: Value(1),
        ),
        const AyahsCompanion(
          surah: Value(2),
          ayah: Value(1),
          textUthmani: Value('الٓمٓ'),
          textSearch: Value('الم'),
          firstPage: Value(2),
        ),
        const AyahsCompanion(
          surah: Value(2),
          ayah: Value(2),
          textUthmani: Value('ذَٰلِكَ ٱلْكِتَٰبُ'),
          textSearch: Value('ذلك الكتب'),
          firstPage: Value(2),
        ),
      ]);
      batch.insertAll(database.pageAyahs, [
        const PageAyahsCompanion(
          page: Value(1),
          surah: Value(1),
          ayah: Value(1),
        ),
        const PageAyahsCompanion(
          page: Value(2),
          surah: Value(2),
          ayah: Value(1),
        ),
        const PageAyahsCompanion(
          page: Value(2),
          surah: Value(2),
          ayah: Value(2),
        ),
      ]);
    });
  });

  tearDown(() => database.close());

  test('returns ordered surahs and finds ayahs', () async {
    final surahs = await repository.listSurahs();
    expect(surahs.map((surah) => surah.number), [1, 2]);
    expect(surahs.first.nameArabic, 'الفَاتِحَةِ');

    final ayah = await repository.findAyah(2, 2);
    expect(ayah?.textUthmani, 'ذَٰلِكَ ٱلْكِتَٰبُ');
    expect(await repository.findAyah(2, 3), isNull);
    expect(await repository.findSurah(3), isNull);
  });

  test('search normalizes queries and requires every term', () async {
    final byDiacritics = await repository.searchAyahs('الرَّحْمَٰنِ');
    expect(byDiacritics.map((ayah) => '${ayah.surah}:${ayah.ayah}'), ['1:1']);

    final byMultipleTerms = await repository.searchAyahs('الرحمن الرحيم');
    expect(byMultipleTerms.map((ayah) => '${ayah.surah}:${ayah.ayah}'), [
      '1:1',
    ]);

    final noMatch = await repository.searchAyahs('الرحمن الكتب');
    expect(noMatch, isEmpty);
    expect(await repository.searchAyahs('   '), isEmpty);
    final limited = await repository.searchAyahs('ا', limit: 1);
    expect(limited, hasLength(1));
  });

  test('returns ordered pages for an ayah', () async {
    expect(await repository.pagesForAyah(2, 1), [2]);
    expect(await repository.pagesForAyah(9, 1), isEmpty);
  });

  test('returns tafsir for an ayah and null when unavailable', () async {
    final fatiha = await repository.tafsirForAyah(1, 1);
    expect(fatiha, isNotNull);
    expect(fatiha, contains('أبتدئ قراءة القرآن باسم الله'));

    final baqarah = await repository.tafsirForAyah(2, 255);
    expect(baqarah, isNotNull);
    expect(baqarah, contains('[255]'));

    expect(await repository.tafsirForAyah(1, 8), isNull);
    expect(await repository.tafsirForAyah(115, 1), isNull);
    expect(await repository.tafsirForAyah(0, 1), isNull);
  });

  test('tafsir data covers every surah and ayah', () {
    final service = QuranService.instance;
    for (var surahNumber = 1; surahNumber <= 114; surahNumber++) {
      final tafsir = service.getTafsir(surahNumber);
      final ayahIds = service
          .getSurah(surahNumber)
          .verses
          .map((ayah) => ayah.id)
          .toSet();
      expect(
        tafsir.keys.toSet(),
        ayahIds,
        reason: 'tafsir ayah ids should match surah $surahNumber',
      );
      expect(
        tafsir.values.every((text) => text.trim().isNotEmpty),
        isTrue,
        reason: 'tafsir text should be non-empty for surah $surahNumber',
      );
    }
  });

  test('returns distinct ordered surahs present on a page', () async {
    await database.batch((batch) {
      batch.insertAll(database.pageAyahs, [
        const PageAyahsCompanion(
          page: Value(3),
          surah: Value(2),
          ayah: Value(2),
        ),
        const PageAyahsCompanion(
          page: Value(3),
          surah: Value(1),
          ayah: Value(7),
        ),
      ]);
    });

    expect((await repository.surahsForPage(1)).map((surah) => surah.number), [
      1,
    ]);
    expect((await repository.surahsForPage(2)).map((surah) => surah.number), [
      2,
    ]);
    expect((await repository.surahsForPage(3)).map((surah) => surah.number), [
      1,
      2,
    ]);
    expect(await repository.surahsForPage(99), isEmpty);
  });
}
