// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_database.dart';

// ignore_for_file: type=lint
class $SurahsTable extends Surahs with TableInfo<$SurahsTable, SurahRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SurahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameArabicMeta = const VerificationMeta(
    'nameArabic',
  );
  @override
  late final GeneratedColumn<String> nameArabic = GeneratedColumn<String>(
    'name_arabic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstPageMeta = const VerificationMeta(
    'firstPage',
  );
  @override
  late final GeneratedColumn<int> firstPage = GeneratedColumn<int>(
    'first_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahCountMeta = const VerificationMeta(
    'ayahCount',
  );
  @override
  late final GeneratedColumn<int> ayahCount = GeneratedColumn<int>(
    'ayah_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    number,
    nameArabic,
    firstPage,
    ayahCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'surahs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SurahRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    }
    if (data.containsKey('name_arabic')) {
      context.handle(
        _nameArabicMeta,
        nameArabic.isAcceptableOrUnknown(data['name_arabic']!, _nameArabicMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArabicMeta);
    }
    if (data.containsKey('first_page')) {
      context.handle(
        _firstPageMeta,
        firstPage.isAcceptableOrUnknown(data['first_page']!, _firstPageMeta),
      );
    } else if (isInserting) {
      context.missing(_firstPageMeta);
    }
    if (data.containsKey('ayah_count')) {
      context.handle(
        _ayahCountMeta,
        ayahCount.isAcceptableOrUnknown(data['ayah_count']!, _ayahCountMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahCountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {number};
  @override
  SurahRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SurahRow(
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      nameArabic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_arabic'],
      )!,
      firstPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_page'],
      )!,
      ayahCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_count'],
      )!,
    );
  }

  @override
  $SurahsTable createAlias(String alias) {
    return $SurahsTable(attachedDatabase, alias);
  }
}

class SurahRow extends DataClass implements Insertable<SurahRow> {
  final int number;
  final String nameArabic;
  final int firstPage;
  final int ayahCount;
  const SurahRow({
    required this.number,
    required this.nameArabic,
    required this.firstPage,
    required this.ayahCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['number'] = Variable<int>(number);
    map['name_arabic'] = Variable<String>(nameArabic);
    map['first_page'] = Variable<int>(firstPage);
    map['ayah_count'] = Variable<int>(ayahCount);
    return map;
  }

  SurahsCompanion toCompanion(bool nullToAbsent) {
    return SurahsCompanion(
      number: Value(number),
      nameArabic: Value(nameArabic),
      firstPage: Value(firstPage),
      ayahCount: Value(ayahCount),
    );
  }

  factory SurahRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SurahRow(
      number: serializer.fromJson<int>(json['number']),
      nameArabic: serializer.fromJson<String>(json['nameArabic']),
      firstPage: serializer.fromJson<int>(json['firstPage']),
      ayahCount: serializer.fromJson<int>(json['ayahCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'number': serializer.toJson<int>(number),
      'nameArabic': serializer.toJson<String>(nameArabic),
      'firstPage': serializer.toJson<int>(firstPage),
      'ayahCount': serializer.toJson<int>(ayahCount),
    };
  }

  SurahRow copyWith({
    int? number,
    String? nameArabic,
    int? firstPage,
    int? ayahCount,
  }) => SurahRow(
    number: number ?? this.number,
    nameArabic: nameArabic ?? this.nameArabic,
    firstPage: firstPage ?? this.firstPage,
    ayahCount: ayahCount ?? this.ayahCount,
  );
  SurahRow copyWithCompanion(SurahsCompanion data) {
    return SurahRow(
      number: data.number.present ? data.number.value : this.number,
      nameArabic: data.nameArabic.present
          ? data.nameArabic.value
          : this.nameArabic,
      firstPage: data.firstPage.present ? data.firstPage.value : this.firstPage,
      ayahCount: data.ayahCount.present ? data.ayahCount.value : this.ayahCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SurahRow(')
          ..write('number: $number, ')
          ..write('nameArabic: $nameArabic, ')
          ..write('firstPage: $firstPage, ')
          ..write('ayahCount: $ayahCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(number, nameArabic, firstPage, ayahCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SurahRow &&
          other.number == this.number &&
          other.nameArabic == this.nameArabic &&
          other.firstPage == this.firstPage &&
          other.ayahCount == this.ayahCount);
}

class SurahsCompanion extends UpdateCompanion<SurahRow> {
  final Value<int> number;
  final Value<String> nameArabic;
  final Value<int> firstPage;
  final Value<int> ayahCount;
  const SurahsCompanion({
    this.number = const Value.absent(),
    this.nameArabic = const Value.absent(),
    this.firstPage = const Value.absent(),
    this.ayahCount = const Value.absent(),
  });
  SurahsCompanion.insert({
    this.number = const Value.absent(),
    required String nameArabic,
    required int firstPage,
    required int ayahCount,
  }) : nameArabic = Value(nameArabic),
       firstPage = Value(firstPage),
       ayahCount = Value(ayahCount);
  static Insertable<SurahRow> custom({
    Expression<int>? number,
    Expression<String>? nameArabic,
    Expression<int>? firstPage,
    Expression<int>? ayahCount,
  }) {
    return RawValuesInsertable({
      if (number != null) 'number': number,
      if (nameArabic != null) 'name_arabic': nameArabic,
      if (firstPage != null) 'first_page': firstPage,
      if (ayahCount != null) 'ayah_count': ayahCount,
    });
  }

  SurahsCompanion copyWith({
    Value<int>? number,
    Value<String>? nameArabic,
    Value<int>? firstPage,
    Value<int>? ayahCount,
  }) {
    return SurahsCompanion(
      number: number ?? this.number,
      nameArabic: nameArabic ?? this.nameArabic,
      firstPage: firstPage ?? this.firstPage,
      ayahCount: ayahCount ?? this.ayahCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (nameArabic.present) {
      map['name_arabic'] = Variable<String>(nameArabic.value);
    }
    if (firstPage.present) {
      map['first_page'] = Variable<int>(firstPage.value);
    }
    if (ayahCount.present) {
      map['ayah_count'] = Variable<int>(ayahCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SurahsCompanion(')
          ..write('number: $number, ')
          ..write('nameArabic: $nameArabic, ')
          ..write('firstPage: $firstPage, ')
          ..write('ayahCount: $ayahCount')
          ..write(')'))
        .toString();
  }
}

class $AyahsTable extends Ayahs with TableInfo<$AyahsTable, AyahRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  @override
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  @override
  late final GeneratedColumn<int> ayah = GeneratedColumn<int>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textUthmaniMeta = const VerificationMeta(
    'textUthmani',
  );
  @override
  late final GeneratedColumn<String> textUthmani = GeneratedColumn<String>(
    'text_uthmani',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textSearchMeta = const VerificationMeta(
    'textSearch',
  );
  @override
  late final GeneratedColumn<String> textSearch = GeneratedColumn<String>(
    'text_search',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstPageMeta = const VerificationMeta(
    'firstPage',
  );
  @override
  late final GeneratedColumn<int> firstPage = GeneratedColumn<int>(
    'first_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    surah,
    ayah,
    textUthmani,
    textSearch,
    firstPage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayahs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AyahRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    if (data.containsKey('text_uthmani')) {
      context.handle(
        _textUthmaniMeta,
        textUthmani.isAcceptableOrUnknown(
          data['text_uthmani']!,
          _textUthmaniMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_textUthmaniMeta);
    }
    if (data.containsKey('text_search')) {
      context.handle(
        _textSearchMeta,
        textSearch.isAcceptableOrUnknown(data['text_search']!, _textSearchMeta),
      );
    } else if (isInserting) {
      context.missing(_textSearchMeta);
    }
    if (data.containsKey('first_page')) {
      context.handle(
        _firstPageMeta,
        firstPage.isAcceptableOrUnknown(data['first_page']!, _firstPageMeta),
      );
    } else if (isInserting) {
      context.missing(_firstPageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {surah, ayah};
  @override
  AyahRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyahRow(
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah'],
      )!,
      textUthmani: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_uthmani'],
      )!,
      textSearch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_search'],
      )!,
      firstPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_page'],
      )!,
    );
  }

  @override
  $AyahsTable createAlias(String alias) {
    return $AyahsTable(attachedDatabase, alias);
  }
}

class AyahRow extends DataClass implements Insertable<AyahRow> {
  final int surah;
  final int ayah;
  final String textUthmani;
  final String textSearch;
  final int firstPage;
  const AyahRow({
    required this.surah,
    required this.ayah,
    required this.textUthmani,
    required this.textSearch,
    required this.firstPage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['surah'] = Variable<int>(surah);
    map['ayah'] = Variable<int>(ayah);
    map['text_uthmani'] = Variable<String>(textUthmani);
    map['text_search'] = Variable<String>(textSearch);
    map['first_page'] = Variable<int>(firstPage);
    return map;
  }

  AyahsCompanion toCompanion(bool nullToAbsent) {
    return AyahsCompanion(
      surah: Value(surah),
      ayah: Value(ayah),
      textUthmani: Value(textUthmani),
      textSearch: Value(textSearch),
      firstPage: Value(firstPage),
    );
  }

  factory AyahRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyahRow(
      surah: serializer.fromJson<int>(json['surah']),
      ayah: serializer.fromJson<int>(json['ayah']),
      textUthmani: serializer.fromJson<String>(json['textUthmani']),
      textSearch: serializer.fromJson<String>(json['textSearch']),
      firstPage: serializer.fromJson<int>(json['firstPage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'surah': serializer.toJson<int>(surah),
      'ayah': serializer.toJson<int>(ayah),
      'textUthmani': serializer.toJson<String>(textUthmani),
      'textSearch': serializer.toJson<String>(textSearch),
      'firstPage': serializer.toJson<int>(firstPage),
    };
  }

  AyahRow copyWith({
    int? surah,
    int? ayah,
    String? textUthmani,
    String? textSearch,
    int? firstPage,
  }) => AyahRow(
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
    textUthmani: textUthmani ?? this.textUthmani,
    textSearch: textSearch ?? this.textSearch,
    firstPage: firstPage ?? this.firstPage,
  );
  AyahRow copyWithCompanion(AyahsCompanion data) {
    return AyahRow(
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
      textUthmani: data.textUthmani.present
          ? data.textUthmani.value
          : this.textUthmani,
      textSearch: data.textSearch.present
          ? data.textSearch.value
          : this.textSearch,
      firstPage: data.firstPage.present ? data.firstPage.value : this.firstPage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyahRow(')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('textSearch: $textSearch, ')
          ..write('firstPage: $firstPage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(surah, ayah, textUthmani, textSearch, firstPage);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyahRow &&
          other.surah == this.surah &&
          other.ayah == this.ayah &&
          other.textUthmani == this.textUthmani &&
          other.textSearch == this.textSearch &&
          other.firstPage == this.firstPage);
}

class AyahsCompanion extends UpdateCompanion<AyahRow> {
  final Value<int> surah;
  final Value<int> ayah;
  final Value<String> textUthmani;
  final Value<String> textSearch;
  final Value<int> firstPage;
  final Value<int> rowid;
  const AyahsCompanion({
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
    this.textUthmani = const Value.absent(),
    this.textSearch = const Value.absent(),
    this.firstPage = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AyahsCompanion.insert({
    required int surah,
    required int ayah,
    required String textUthmani,
    required String textSearch,
    required int firstPage,
    this.rowid = const Value.absent(),
  }) : surah = Value(surah),
       ayah = Value(ayah),
       textUthmani = Value(textUthmani),
       textSearch = Value(textSearch),
       firstPage = Value(firstPage);
  static Insertable<AyahRow> custom({
    Expression<int>? surah,
    Expression<int>? ayah,
    Expression<String>? textUthmani,
    Expression<String>? textSearch,
    Expression<int>? firstPage,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
      if (textUthmani != null) 'text_uthmani': textUthmani,
      if (textSearch != null) 'text_search': textSearch,
      if (firstPage != null) 'first_page': firstPage,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AyahsCompanion copyWith({
    Value<int>? surah,
    Value<int>? ayah,
    Value<String>? textUthmani,
    Value<String>? textSearch,
    Value<int>? firstPage,
    Value<int>? rowid,
  }) {
    return AyahsCompanion(
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
      textUthmani: textUthmani ?? this.textUthmani,
      textSearch: textSearch ?? this.textSearch,
      firstPage: firstPage ?? this.firstPage,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<int>(ayah.value);
    }
    if (textUthmani.present) {
      map['text_uthmani'] = Variable<String>(textUthmani.value);
    }
    if (textSearch.present) {
      map['text_search'] = Variable<String>(textSearch.value);
    }
    if (firstPage.present) {
      map['first_page'] = Variable<int>(firstPage.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahsCompanion(')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('textSearch: $textSearch, ')
          ..write('firstPage: $firstPage, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PagesTable extends Pages with TableInfo<$PagesTable, PageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  @override
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  @override
  late final GeneratedColumn<int> ayah = GeneratedColumn<int>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [number, surah, ayah];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<PageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    }
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {number};
  @override
  PageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PageRow(
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah'],
      )!,
    );
  }

  @override
  $PagesTable createAlias(String alias) {
    return $PagesTable(attachedDatabase, alias);
  }
}

class PageRow extends DataClass implements Insertable<PageRow> {
  final int number;
  final int surah;
  final int ayah;
  const PageRow({
    required this.number,
    required this.surah,
    required this.ayah,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['number'] = Variable<int>(number);
    map['surah'] = Variable<int>(surah);
    map['ayah'] = Variable<int>(ayah);
    return map;
  }

  PagesCompanion toCompanion(bool nullToAbsent) {
    return PagesCompanion(
      number: Value(number),
      surah: Value(surah),
      ayah: Value(ayah),
    );
  }

  factory PageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PageRow(
      number: serializer.fromJson<int>(json['number']),
      surah: serializer.fromJson<int>(json['surah']),
      ayah: serializer.fromJson<int>(json['ayah']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'number': serializer.toJson<int>(number),
      'surah': serializer.toJson<int>(surah),
      'ayah': serializer.toJson<int>(ayah),
    };
  }

  PageRow copyWith({int? number, int? surah, int? ayah}) => PageRow(
    number: number ?? this.number,
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
  );
  PageRow copyWithCompanion(PagesCompanion data) {
    return PageRow(
      number: data.number.present ? data.number.value : this.number,
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PageRow(')
          ..write('number: $number, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(number, surah, ayah);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PageRow &&
          other.number == this.number &&
          other.surah == this.surah &&
          other.ayah == this.ayah);
}

class PagesCompanion extends UpdateCompanion<PageRow> {
  final Value<int> number;
  final Value<int> surah;
  final Value<int> ayah;
  const PagesCompanion({
    this.number = const Value.absent(),
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
  });
  PagesCompanion.insert({
    this.number = const Value.absent(),
    required int surah,
    required int ayah,
  }) : surah = Value(surah),
       ayah = Value(ayah);
  static Insertable<PageRow> custom({
    Expression<int>? number,
    Expression<int>? surah,
    Expression<int>? ayah,
  }) {
    return RawValuesInsertable({
      if (number != null) 'number': number,
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
    });
  }

  PagesCompanion copyWith({
    Value<int>? number,
    Value<int>? surah,
    Value<int>? ayah,
  }) {
    return PagesCompanion(
      number: number ?? this.number,
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<int>(ayah.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PagesCompanion(')
          ..write('number: $number, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah')
          ..write(')'))
        .toString();
  }
}

class $PageAyahsTable extends PageAyahs
    with TableInfo<$PageAyahsTable, PageAyahRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PageAyahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  @override
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  @override
  late final GeneratedColumn<int> ayah = GeneratedColumn<int>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [page, surah, ayah];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'page_ayahs';
  @override
  VerificationContext validateIntegrity(
    Insertable<PageAyahRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {page, surah, ayah};
  @override
  PageAyahRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PageAyahRow(
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah'],
      )!,
    );
  }

  @override
  $PageAyahsTable createAlias(String alias) {
    return $PageAyahsTable(attachedDatabase, alias);
  }
}

class PageAyahRow extends DataClass implements Insertable<PageAyahRow> {
  final int page;
  final int surah;
  final int ayah;
  const PageAyahRow({
    required this.page,
    required this.surah,
    required this.ayah,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['page'] = Variable<int>(page);
    map['surah'] = Variable<int>(surah);
    map['ayah'] = Variable<int>(ayah);
    return map;
  }

  PageAyahsCompanion toCompanion(bool nullToAbsent) {
    return PageAyahsCompanion(
      page: Value(page),
      surah: Value(surah),
      ayah: Value(ayah),
    );
  }

  factory PageAyahRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PageAyahRow(
      page: serializer.fromJson<int>(json['page']),
      surah: serializer.fromJson<int>(json['surah']),
      ayah: serializer.fromJson<int>(json['ayah']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'page': serializer.toJson<int>(page),
      'surah': serializer.toJson<int>(surah),
      'ayah': serializer.toJson<int>(ayah),
    };
  }

  PageAyahRow copyWith({int? page, int? surah, int? ayah}) => PageAyahRow(
    page: page ?? this.page,
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
  );
  PageAyahRow copyWithCompanion(PageAyahsCompanion data) {
    return PageAyahRow(
      page: data.page.present ? data.page.value : this.page,
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PageAyahRow(')
          ..write('page: $page, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(page, surah, ayah);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PageAyahRow &&
          other.page == this.page &&
          other.surah == this.surah &&
          other.ayah == this.ayah);
}

class PageAyahsCompanion extends UpdateCompanion<PageAyahRow> {
  final Value<int> page;
  final Value<int> surah;
  final Value<int> ayah;
  final Value<int> rowid;
  const PageAyahsCompanion({
    this.page = const Value.absent(),
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PageAyahsCompanion.insert({
    required int page,
    required int surah,
    required int ayah,
    this.rowid = const Value.absent(),
  }) : page = Value(page),
       surah = Value(surah),
       ayah = Value(ayah);
  static Insertable<PageAyahRow> custom({
    Expression<int>? page,
    Expression<int>? surah,
    Expression<int>? ayah,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (page != null) 'page': page,
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PageAyahsCompanion copyWith({
    Value<int>? page,
    Value<int>? surah,
    Value<int>? ayah,
    Value<int>? rowid,
  }) {
    return PageAyahsCompanion(
      page: page ?? this.page,
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<int>(ayah.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PageAyahsCompanion(')
          ..write('page: $page, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ContentDatabase extends GeneratedDatabase {
  _$ContentDatabase(QueryExecutor e) : super(e);
  $ContentDatabaseManager get managers => $ContentDatabaseManager(this);
  late final $SurahsTable surahs = $SurahsTable(this);
  late final $AyahsTable ayahs = $AyahsTable(this);
  late final $PagesTable pages = $PagesTable(this);
  late final $PageAyahsTable pageAyahs = $PageAyahsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    surahs,
    ayahs,
    pages,
    pageAyahs,
  ];
}

typedef $$SurahsTableCreateCompanionBuilder =
    SurahsCompanion Function({
      Value<int> number,
      required String nameArabic,
      required int firstPage,
      required int ayahCount,
    });
typedef $$SurahsTableUpdateCompanionBuilder =
    SurahsCompanion Function({
      Value<int> number,
      Value<String> nameArabic,
      Value<int> firstPage,
      Value<int> ayahCount,
    });

class $$SurahsTableFilterComposer
    extends Composer<_$ContentDatabase, $SurahsTable> {
  $$SurahsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameArabic => $composableBuilder(
    column: $table.nameArabic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstPage => $composableBuilder(
    column: $table.firstPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahCount => $composableBuilder(
    column: $table.ayahCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SurahsTableOrderingComposer
    extends Composer<_$ContentDatabase, $SurahsTable> {
  $$SurahsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameArabic => $composableBuilder(
    column: $table.nameArabic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstPage => $composableBuilder(
    column: $table.firstPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahCount => $composableBuilder(
    column: $table.ayahCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SurahsTableAnnotationComposer
    extends Composer<_$ContentDatabase, $SurahsTable> {
  $$SurahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get nameArabic => $composableBuilder(
    column: $table.nameArabic,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstPage =>
      $composableBuilder(column: $table.firstPage, builder: (column) => column);

  GeneratedColumn<int> get ayahCount =>
      $composableBuilder(column: $table.ayahCount, builder: (column) => column);
}

class $$SurahsTableTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          $SurahsTable,
          SurahRow,
          $$SurahsTableFilterComposer,
          $$SurahsTableOrderingComposer,
          $$SurahsTableAnnotationComposer,
          $$SurahsTableCreateCompanionBuilder,
          $$SurahsTableUpdateCompanionBuilder,
          (SurahRow, BaseReferences<_$ContentDatabase, $SurahsTable, SurahRow>),
          SurahRow,
          PrefetchHooks Function()
        > {
  $$SurahsTableTableManager(_$ContentDatabase db, $SurahsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SurahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SurahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SurahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> number = const Value.absent(),
                Value<String> nameArabic = const Value.absent(),
                Value<int> firstPage = const Value.absent(),
                Value<int> ayahCount = const Value.absent(),
              }) => SurahsCompanion(
                number: number,
                nameArabic: nameArabic,
                firstPage: firstPage,
                ayahCount: ayahCount,
              ),
          createCompanionCallback:
              ({
                Value<int> number = const Value.absent(),
                required String nameArabic,
                required int firstPage,
                required int ayahCount,
              }) => SurahsCompanion.insert(
                number: number,
                nameArabic: nameArabic,
                firstPage: firstPage,
                ayahCount: ayahCount,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SurahsTableProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      $SurahsTable,
      SurahRow,
      $$SurahsTableFilterComposer,
      $$SurahsTableOrderingComposer,
      $$SurahsTableAnnotationComposer,
      $$SurahsTableCreateCompanionBuilder,
      $$SurahsTableUpdateCompanionBuilder,
      (SurahRow, BaseReferences<_$ContentDatabase, $SurahsTable, SurahRow>),
      SurahRow,
      PrefetchHooks Function()
    >;
typedef $$AyahsTableCreateCompanionBuilder =
    AyahsCompanion Function({
      required int surah,
      required int ayah,
      required String textUthmani,
      required String textSearch,
      required int firstPage,
      Value<int> rowid,
    });
typedef $$AyahsTableUpdateCompanionBuilder =
    AyahsCompanion Function({
      Value<int> surah,
      Value<int> ayah,
      Value<String> textUthmani,
      Value<String> textSearch,
      Value<int> firstPage,
      Value<int> rowid,
    });

class $$AyahsTableFilterComposer
    extends Composer<_$ContentDatabase, $AyahsTable> {
  $$AyahsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textSearch => $composableBuilder(
    column: $table.textSearch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstPage => $composableBuilder(
    column: $table.firstPage,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AyahsTableOrderingComposer
    extends Composer<_$ContentDatabase, $AyahsTable> {
  $$AyahsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textSearch => $composableBuilder(
    column: $table.textSearch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstPage => $composableBuilder(
    column: $table.firstPage,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AyahsTableAnnotationComposer
    extends Composer<_$ContentDatabase, $AyahsTable> {
  $$AyahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<int> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);

  GeneratedColumn<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textSearch => $composableBuilder(
    column: $table.textSearch,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstPage =>
      $composableBuilder(column: $table.firstPage, builder: (column) => column);
}

class $$AyahsTableTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          $AyahsTable,
          AyahRow,
          $$AyahsTableFilterComposer,
          $$AyahsTableOrderingComposer,
          $$AyahsTableAnnotationComposer,
          $$AyahsTableCreateCompanionBuilder,
          $$AyahsTableUpdateCompanionBuilder,
          (AyahRow, BaseReferences<_$ContentDatabase, $AyahsTable, AyahRow>),
          AyahRow,
          PrefetchHooks Function()
        > {
  $$AyahsTableTableManager(_$ContentDatabase db, $AyahsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> surah = const Value.absent(),
                Value<int> ayah = const Value.absent(),
                Value<String> textUthmani = const Value.absent(),
                Value<String> textSearch = const Value.absent(),
                Value<int> firstPage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AyahsCompanion(
                surah: surah,
                ayah: ayah,
                textUthmani: textUthmani,
                textSearch: textSearch,
                firstPage: firstPage,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int surah,
                required int ayah,
                required String textUthmani,
                required String textSearch,
                required int firstPage,
                Value<int> rowid = const Value.absent(),
              }) => AyahsCompanion.insert(
                surah: surah,
                ayah: ayah,
                textUthmani: textUthmani,
                textSearch: textSearch,
                firstPage: firstPage,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AyahsTableProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      $AyahsTable,
      AyahRow,
      $$AyahsTableFilterComposer,
      $$AyahsTableOrderingComposer,
      $$AyahsTableAnnotationComposer,
      $$AyahsTableCreateCompanionBuilder,
      $$AyahsTableUpdateCompanionBuilder,
      (AyahRow, BaseReferences<_$ContentDatabase, $AyahsTable, AyahRow>),
      AyahRow,
      PrefetchHooks Function()
    >;
typedef $$PagesTableCreateCompanionBuilder =
    PagesCompanion Function({
      Value<int> number,
      required int surah,
      required int ayah,
    });
typedef $$PagesTableUpdateCompanionBuilder =
    PagesCompanion Function({
      Value<int> number,
      Value<int> surah,
      Value<int> ayah,
    });

class $$PagesTableFilterComposer
    extends Composer<_$ContentDatabase, $PagesTable> {
  $$PagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PagesTableOrderingComposer
    extends Composer<_$ContentDatabase, $PagesTable> {
  $$PagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PagesTableAnnotationComposer
    extends Composer<_$ContentDatabase, $PagesTable> {
  $$PagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<int> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);
}

class $$PagesTableTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          $PagesTable,
          PageRow,
          $$PagesTableFilterComposer,
          $$PagesTableOrderingComposer,
          $$PagesTableAnnotationComposer,
          $$PagesTableCreateCompanionBuilder,
          $$PagesTableUpdateCompanionBuilder,
          (PageRow, BaseReferences<_$ContentDatabase, $PagesTable, PageRow>),
          PageRow,
          PrefetchHooks Function()
        > {
  $$PagesTableTableManager(_$ContentDatabase db, $PagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> number = const Value.absent(),
                Value<int> surah = const Value.absent(),
                Value<int> ayah = const Value.absent(),
              }) => PagesCompanion(number: number, surah: surah, ayah: ayah),
          createCompanionCallback:
              ({
                Value<int> number = const Value.absent(),
                required int surah,
                required int ayah,
              }) => PagesCompanion.insert(
                number: number,
                surah: surah,
                ayah: ayah,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PagesTableProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      $PagesTable,
      PageRow,
      $$PagesTableFilterComposer,
      $$PagesTableOrderingComposer,
      $$PagesTableAnnotationComposer,
      $$PagesTableCreateCompanionBuilder,
      $$PagesTableUpdateCompanionBuilder,
      (PageRow, BaseReferences<_$ContentDatabase, $PagesTable, PageRow>),
      PageRow,
      PrefetchHooks Function()
    >;
typedef $$PageAyahsTableCreateCompanionBuilder =
    PageAyahsCompanion Function({
      required int page,
      required int surah,
      required int ayah,
      Value<int> rowid,
    });
typedef $$PageAyahsTableUpdateCompanionBuilder =
    PageAyahsCompanion Function({
      Value<int> page,
      Value<int> surah,
      Value<int> ayah,
      Value<int> rowid,
    });

class $$PageAyahsTableFilterComposer
    extends Composer<_$ContentDatabase, $PageAyahsTable> {
  $$PageAyahsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PageAyahsTableOrderingComposer
    extends Composer<_$ContentDatabase, $PageAyahsTable> {
  $$PageAyahsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PageAyahsTableAnnotationComposer
    extends Composer<_$ContentDatabase, $PageAyahsTable> {
  $$PageAyahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<int> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);
}

class $$PageAyahsTableTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          $PageAyahsTable,
          PageAyahRow,
          $$PageAyahsTableFilterComposer,
          $$PageAyahsTableOrderingComposer,
          $$PageAyahsTableAnnotationComposer,
          $$PageAyahsTableCreateCompanionBuilder,
          $$PageAyahsTableUpdateCompanionBuilder,
          (
            PageAyahRow,
            BaseReferences<_$ContentDatabase, $PageAyahsTable, PageAyahRow>,
          ),
          PageAyahRow,
          PrefetchHooks Function()
        > {
  $$PageAyahsTableTableManager(_$ContentDatabase db, $PageAyahsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PageAyahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PageAyahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PageAyahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> page = const Value.absent(),
                Value<int> surah = const Value.absent(),
                Value<int> ayah = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PageAyahsCompanion(
                page: page,
                surah: surah,
                ayah: ayah,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int page,
                required int surah,
                required int ayah,
                Value<int> rowid = const Value.absent(),
              }) => PageAyahsCompanion.insert(
                page: page,
                surah: surah,
                ayah: ayah,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PageAyahsTableProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      $PageAyahsTable,
      PageAyahRow,
      $$PageAyahsTableFilterComposer,
      $$PageAyahsTableOrderingComposer,
      $$PageAyahsTableAnnotationComposer,
      $$PageAyahsTableCreateCompanionBuilder,
      $$PageAyahsTableUpdateCompanionBuilder,
      (
        PageAyahRow,
        BaseReferences<_$ContentDatabase, $PageAyahsTable, PageAyahRow>,
      ),
      PageAyahRow,
      PrefetchHooks Function()
    >;

class $ContentDatabaseManager {
  final _$ContentDatabase _db;
  $ContentDatabaseManager(this._db);
  $$SurahsTableTableManager get surahs =>
      $$SurahsTableTableManager(_db, _db.surahs);
  $$AyahsTableTableManager get ayahs =>
      $$AyahsTableTableManager(_db, _db.ayahs);
  $$PagesTableTableManager get pages =>
      $$PagesTableTableManager(_db, _db.pages);
  $$PageAyahsTableTableManager get pageAyahs =>
      $$PageAyahsTableTableManager(_db, _db.pageAyahs);
}
