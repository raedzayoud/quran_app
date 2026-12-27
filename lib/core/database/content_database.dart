import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

part 'content_database.g.dart';

@DataClassName('SurahRow')
class Surahs extends Table {
  IntColumn get number => integer()();
  TextColumn get nameArabic => text().named('name_arabic')();
  IntColumn get firstPage => integer().named('first_page')();
  IntColumn get ayahCount => integer().named('ayah_count')();

  @override
  Set<Column> get primaryKey => {number};
}

@DataClassName('AyahRow')
class Ayahs extends Table {
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();
  TextColumn get textUthmani => text().named('text_uthmani')();
  TextColumn get textSearch => text().named('text_search')();
  IntColumn get firstPage => integer().named('first_page')();

  @override
  Set<Column> get primaryKey => {surah, ayah};
}

@DataClassName('PageRow')
class Pages extends Table {
  IntColumn get number => integer()();
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();

  @override
  Set<Column> get primaryKey => {number};
}

@DataClassName('PageAyahRow')
class PageAyahs extends Table {
  IntColumn get page => integer()();
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();

  @override
  Set<Column> get primaryKey => {page, surah, ayah};
}

@DriftDatabase(tables: [Surahs, Ayahs, Pages, PageAyahs])
class ContentDatabase extends _$ContentDatabase {
  ContentDatabase(super.e);

  static const String assetPath = 'assets/database/quran.sqlite';
  static const String schemaVersionInAsset = '1';

  @override
  int get schemaVersion => 1;

  static Future<ContentDatabase> openBundled() async {
    final directory = await getApplicationSupportDirectory();
    await directory.create(recursive: true);
    final file = File(
      '${directory.path}${Platform.pathSeparator}quran_content_v$schemaVersionInAsset.sqlite',
    );
    final asset = await rootBundle.load(assetPath);
    final bytes = asset.buffer.asUint8List(
      asset.offsetInBytes,
      asset.lengthInBytes,
    );

    if (!await file.exists() ||
        await file.length() != bytes.length ||
        !await _hasSqliteHeader(file)) {
      final temp = File('${file.path}.tmp');
      await temp.writeAsBytes(bytes, flush: true);
      await temp.rename(file.path);
    }

    return ContentDatabase(
      NativeDatabase(
        file,
        enableMigrations: false,
        setup: (db) => db.execute('PRAGMA query_only = ON'),
      ),
    );
  }

  static Future<bool> _hasSqliteHeader(File file) async {
    final handle = await file.open();
    try {
      final header = await handle.read(16);
      return header.length == 16 &&
          String.fromCharCodes(header) == 'SQLite format 3\u0000';
    } finally {
      await handle.close();
    }
  }
}
