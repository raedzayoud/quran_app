import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/database/content_database.dart';
import 'package:quran/features/quran/domain/entities/quran_entities.dart';
import 'package:quran_mushaf/quran_mushaf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled database matches quran_mushaf Madani pages and text', () async {
    final madina = MadinaPageData.loadFromJsonString(
      await rootBundle.loadString(MadinaPageData.assetPath),
    );
    final asset = await rootBundle.load(ContentDatabase.assetPath);
    final temp = Directory.systemTemp.createTempSync('quran_content_test_');
    final file = File('${temp.path}${Platform.pathSeparator}quran.sqlite');
    await file.writeAsBytes(
      asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes),
      flush: true,
    );
    final database = ContentDatabase(
      NativeDatabase(file, enableMigrations: false),
    );

    try {
      final expectedWords = <AyahRef, List<String>>{};
      final expectedFirstPage = <AyahRef, int>{};
      final expectedPageRefs = <int, Set<AyahRef>>{};
      final expectedSurahNames = <int, String>{};
      final expectedSurahFirstPage = <int, int>{};

      for (
        var pageNumber = 1;
        pageNumber <= MadinaPageData.totalPages;
        pageNumber++
      ) {
        final page = madina.page(pageNumber);
        final refsOnPage = <AyahRef>{};

        for (final line in page.lines) {
          if (line.kind == MadinaLineKind.surahHeader) {
            final surah = line.surah;
            expect(surah, isNotNull);
            expectedSurahNames[surah!] = line.text
                .substring(MadinaPageData.surahHeaderPrefix.length)
                .trim();
            expectedSurahFirstPage[surah] = pageNumber;
            continue;
          }

          for (final word in line.words) {
            final ref = AyahRef(word.surah, word.ayah);
            refsOnPage.add(ref);
            (expectedWords[ref] ??= []).add(
              line.text.substring(word.start, word.end),
            );
            expectedFirstPage.putIfAbsent(ref, () => pageNumber);
          }
          for (final mark in line.marks) {
            refsOnPage.add(AyahRef(line.surah!, mark.ayah));
          }
        }
        expectedPageRefs[pageNumber] = refsOnPage;
      }

      expect(expectedSurahNames, hasLength(114));
      expect(expectedWords, hasLength(6236));

      final surahRows = await database.select(database.surahs).get();
      final ayahRows = await database.select(database.ayahs).get();
      final pageRows = await database.select(database.pages).get();
      final pageAyahRows = await database.select(database.pageAyahs).get();

      expect(surahRows, hasLength(114));
      expect(ayahRows, hasLength(6236));
      expect(pageRows, hasLength(604));
      expect(pageAyahRows, hasLength(6236));

      final ayahCounts = <int, int>{};
      final ayahsByRef = <AyahRef, AyahRow>{};
      for (final row in ayahRows) {
        ayahCounts[row.surah] = (ayahCounts[row.surah] ?? 0) + 1;
        ayahsByRef[AyahRef(row.surah, row.ayah)] = row;
      }

      for (final row in surahRows) {
        expect(
          row.nameArabic,
          expectedSurahNames[row.number],
          reason: 'surah ${row.number}',
        );
        expect(
          row.firstPage,
          expectedSurahFirstPage[row.number],
          reason: 'surah ${row.number}',
        );
        expect(
          row.ayahCount,
          ayahCounts[row.number],
          reason: 'surah ${row.number}',
        );
      }

      for (final row in ayahRows) {
        final ref = AyahRef(row.surah, row.ayah);
        expect(
          row.textUthmani,
          expectedWords[ref]?.join(' '),
          reason: '$ref text',
        );
        expect(
          row.firstPage,
          expectedFirstPage[ref],
          reason: '$ref first page',
        );
      }
      expect(ayahsByRef.keys.toSet(), expectedWords.keys.toSet());

      final actualPageRefs = <int, Set<AyahRef>>{};
      for (final row in pageAyahRows) {
        (actualPageRefs[row.page] ??= {}).add(AyahRef(row.surah, row.ayah));
      }
      for (
        var pageNumber = 1;
        pageNumber <= MadinaPageData.totalPages;
        pageNumber++
      ) {
        expect(
          actualPageRefs[pageNumber],
          expectedPageRefs[pageNumber],
          reason: 'page $pageNumber ayah refs',
        );
      }

      final pagesByNumber = {for (final row in pageRows) row.number: row};
      for (
        var pageNumber = 1;
        pageNumber <= MadinaPageData.totalPages;
        pageNumber++
      ) {
        final page = madina.page(pageNumber);
        AyahRef? firstNewAyah;
        for (final line in page.lines) {
          for (final word in line.words) {
            final ref = AyahRef(word.surah, word.ayah);
            if (expectedFirstPage[ref] == pageNumber) {
              firstNewAyah = ref;
              break;
            }
          }
          if (firstNewAyah != null) break;
        }
        expect(firstNewAyah, isNotNull, reason: 'page $pageNumber first ayah');
        final row = pagesByNumber[pageNumber];
        expect(
          row?.surah,
          firstNewAyah!.surah,
          reason: 'page $pageNumber opening surah',
        );
        expect(
          row?.ayah,
          firstNewAyah.ayah,
          reason: 'page $pageNumber opening ayah',
        );
      }

      final integrity = await database
          .customSelect('PRAGMA integrity_check')
          .getSingle();
      expect(integrity.data.values.single, 'ok');
      final source = await database
          .customSelect("SELECT value FROM meta WHERE key = 'source'")
          .getSingle();
      expect(source.data.values.single, 'quran_mushaf 0.2.1');
    } finally {
      await database.close();
      temp.deleteSync(recursive: true);
    }
  });
}
