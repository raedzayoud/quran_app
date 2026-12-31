import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/app/app.dart';
import 'package:quran/app/app_dependencies.dart';
import 'package:quran/app/app_locale.dart';
import 'package:quran/app/theme/reader_palette.dart';
import 'package:quran/features/athkar/domain/entities/athkar_entities.dart';
import 'package:quran/features/athkar/domain/repositories/athkar_repository.dart';
import 'package:quran/features/bookmarks/domain/entities/bookmark.dart';
import 'package:quran/features/bookmarks/domain/entities/page_bookmark.dart';
import 'package:quran/features/bookmarks/domain/repositories/bookmarks_repository.dart';
import 'package:quran/features/bookmarks/presentation/screens/library_screen.dart';
import 'package:quran/features/notes/domain/entities/note.dart';
import 'package:quran/features/notes/domain/repositories/notes_repository.dart';
import 'package:quran/features/quran/domain/entities/quran_entities.dart';
import 'package:quran/features/quran/domain/repositories/quran_repository.dart';
import 'package:quran/features/quran/presentation/models/reader_target.dart';
import 'package:quran/features/quran/presentation/screens/index_screen.dart';
import 'package:quran/features/qibla/presentation/screens/qibla_screen.dart';
import 'package:quran/features/quran/presentation/widgets/ayah_actions_sheet.dart';
import 'package:quran/features/reading_progress/domain/repositories/reading_progress_repository.dart';
import 'package:quran/features/search/presentation/screens/search_screen.dart';
import 'package:quran/features/settings/data/repositories/shared_preferences_settings_repository.dart';
import 'package:quran/features/settings/domain/entities/reader_preferences.dart';
import 'package:quran/features/tasbih/presentation/screens/tasbih_screen.dart';
import 'package:quran/features/settings/presentation/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('QuranApp shell', () {
    testWidgets(
      'shows home, opens the saved page, saves theme, and flushes progress on exit',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final sharedPreferences = await SharedPreferences.getInstance();
        final settingsRepository = SharedPreferencesSettingsRepository(
          sharedPreferences,
        );
        final progress = _FakeReadingProgressRepository(42);
        final bookmarks = _FakeBookmarksRepository([]);
        final notes = _FakeNotesRepository([]);
        final dependencies = AppDependencies(
          quranRepository: _FakeQuranRepository(),
          bookmarksRepository: bookmarks,
          notesRepository: notes,
          readingProgressRepository: progress,
          settingsRepository: settingsRepository,
          athkarRepository: _FakeAthkarRepository(),
        );
        addTearDown(() async {
          await dependencies.dispose();
          await bookmarks.dispose();
          await notes.dispose();
        });

        await tester.pumpWidget(
          QuranApp(
            dependencies: dependencies,
            initialPreferences: const ReaderPreferences(),
            initialPage: 42,
          ),
        );
        await tester.pump();
        expect(find.text('الرئيسية'), findsOneWidget);
        expect(find.text('المصحف'), findsOneWidget);
        expect(find.text('الأذكار'), findsOneWidget);
        expect(find.text('الحديث'), findsNothing);
        expect(find.text('حديث عشوائي'), findsNothing);
        expect(find.text('القبلة'), findsOneWidget);
        expect(find.text('التسبيح'), findsOneWidget);
        expect(find.text('متابعة القراءة'), findsOneWidget);
        expect(find.text('افتح المصحف'), findsOneWidget);
        expect(find.text('الأقسام'), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.text('الأذكار'))),
          TextDirection.rtl,
        );

        await tester.tap(find.text('المصحف'));
        await _finishRouteTransition(tester);
        expect(find.text('المصحف المدني'), findsOneWidget);
        expect(find.text('الصفحة ٤٢ من ٦٠٤'), findsOneWidget);
        expect(progress.loadCalls, 1);

        await tester.tap(find.byTooltip('الإعدادات'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        final settingsTitle = find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.text('الإعدادات'),
        );
        expect(settingsTitle, findsOneWidget);

        await tester.tap(find.text('داكن'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect((await settingsRepository.load()).theme, ReaderThemeChoice.dark);
        expect(
          Theme.of(tester.element(settingsTitle)).brightness,
          Brightness.dark,
        );

        Navigator.of(tester.element(settingsTitle)).pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('الصفحة ٤٢ من ٦٠٤'), findsOneWidget);

        await tester.tap(find.byTooltip('الصفحة التالية'));
        await tester.pump();
        expect(find.text('الصفحة ٤٣ من ٦٠٤'), findsOneWidget);

        await tester.tap(find.byTooltip('العودة إلى الرئيسية'));
        await _finishRouteTransition(tester);
        expect(find.text('الرئيسية'), findsOneWidget);
        expect(find.text('المصحف المدني'), findsNothing);
        expect(progress.page, 43);

        await tester.tap(find.text('المصحف'));
        await _finishRouteTransition(tester);
        expect(find.text('الصفحة ٤٣ من ٦٠٤'), findsOneWidget);
        expect(progress.loadCalls, 2);
      },
    );

    testWidgets('shows the Arabic welcome page until dismissed', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final sharedPreferences = await SharedPreferences.getInstance();
      final settingsRepository = SharedPreferencesSettingsRepository(
        sharedPreferences,
      );
      final progress = _FakeReadingProgressRepository(null);
      final bookmarks = _FakeBookmarksRepository([]);
      final notes = _FakeNotesRepository([]);
      final dependencies = AppDependencies(
        quranRepository: _FakeQuranRepository(),
        bookmarksRepository: bookmarks,
        notesRepository: notes,
        readingProgressRepository: progress,
        settingsRepository: settingsRepository,
        athkarRepository: _FakeAthkarRepository(),
      );
      addTearDown(() async {
        await dependencies.dispose();
        await bookmarks.dispose();
        await notes.dispose();
      });

      await tester.pumpWidget(
        QuranApp(
          dependencies: dependencies,
          initialPreferences: const ReaderPreferences(),
          initialPage: 1,
          showWelcome: true,
        ),
      );
      await tester.pump();

      expect(find.text('أهلًا بك في تَدَبُّر'), findsOneWidget);
      expect(find.text('قراءة دون اتصال'), findsOneWidget);
      expect(find.text('ابدأ القراءة'), findsOneWidget);
      expect(find.text('الرئيسية'), findsNothing);
      expect(find.text('المصحف'), findsNothing);
      expect(
        Directionality.of(tester.element(find.text('ابدأ القراءة'))),
        TextDirection.rtl,
      );

      await tester.tap(find.text('ابدأ القراءة'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('الأذكار'), findsOneWidget);
      expect(find.text('المصحف المدني'), findsNothing);
      expect(await settingsRepository.hasSeenWelcome(), isTrue);

      await tester.tap(find.text('المصحف'));
      await _finishRouteTransition(tester);
      expect(find.text('المصحف المدني'), findsOneWidget);
      expect(find.text('الصفحة ١ من ٦٠٤'), findsOneWidget);
    });

    testWidgets('labels header actions and toggles page bookmarks', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final settingsRepository = SharedPreferencesSettingsRepository(
        await SharedPreferences.getInstance(),
      );
      final bookmarks = _FakeBookmarksRepository([]);
      final notes = _FakeNotesRepository([]);
      final dependencies = AppDependencies(
        quranRepository: _FakeQuranRepository(),
        bookmarksRepository: bookmarks,
        notesRepository: notes,
        readingProgressRepository: _FakeReadingProgressRepository(42),
        settingsRepository: settingsRepository,
        athkarRepository: _FakeAthkarRepository(),
      );
      addTearDown(() async {
        await dependencies.dispose();
        await bookmarks.dispose();
        await notes.dispose();
      });

      await tester.pumpWidget(
        QuranApp(
          dependencies: dependencies,
          initialPreferences: const ReaderPreferences(),
          initialPage: 42,
        ),
      );
      await tester.pump();
      await tester.tap(find.text('المصحف'));
      await _finishRouteTransition(tester);

      expect(find.text('فهرس السور'), findsOneWidget);
      expect(find.text('البحث'), findsNothing);
      expect(find.text('المحفوظات'), findsOneWidget);
      expect(find.text('الإعدادات'), findsOneWidget);
      expect(find.text('حفظ الصفحة'), findsOneWidget);
      expect(find.text('إزالة الحفظ'), findsNothing);

      await tester.tap(find.text('حفظ الصفحة'));
      await tester.pump();
      await tester.pump();
      expect(bookmarks.savedPages, [42]);
      expect(find.text('إزالة الحفظ'), findsOneWidget);
      expect(find.text('تم حفظ الصفحة.'), findsOneWidget);

      await tester.tap(find.byTooltip('الصفحة التالية'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('الصفحة ٤٣ من ٦٠٤'), findsOneWidget);
      expect(find.text('حفظ الصفحة'), findsOneWidget);

      await tester.tap(find.text('حفظ الصفحة'));
      await tester.pump();
      await tester.pump();
      expect(bookmarks.savedPages, [42, 43]);
      expect(find.text('إزالة الحفظ'), findsOneWidget);

      await tester.tap(find.text('إزالة الحفظ'));
      await tester.pump();
      await tester.pump();
      expect(bookmarks.removedPages, [43]);
      expect(find.text('حفظ الصفحة'), findsOneWidget);
      expect(find.text('تمت إزالة الصفحة من المحفوظات.'), findsOneWidget);

      await tester.tap(find.byTooltip('الصفحة السابقة'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('الصفحة ٤٢ من ٦٠٤'), findsOneWidget);
      expect(find.text('إزالة الحفظ'), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(milliseconds: 500));
    });

    testWidgets('opens library and settings from home', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final bookmarks = _FakeBookmarksRepository([]);
      final notes = _FakeNotesRepository([]);
      final dependencies = AppDependencies(
        quranRepository: _FakeQuranRepository(),
        bookmarksRepository: bookmarks,
        notesRepository: notes,
        readingProgressRepository: _FakeReadingProgressRepository(42),
        settingsRepository: SharedPreferencesSettingsRepository(
          await SharedPreferences.getInstance(),
        ),
        athkarRepository: _FakeAthkarRepository(),
      );
      addTearDown(() async {
        await dependencies.dispose();
        await bookmarks.dispose();
        await notes.dispose();
      });

      await tester.pumpWidget(
        QuranApp(
          dependencies: dependencies,
          initialPreferences: const ReaderPreferences(),
          initialPage: 42,
        ),
      );
      await tester.pump();

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.tap(find.text('المحفوظات'));
      await tester.pumpAndSettle();
      expect(find.text('العلامات المرجعية والملاحظات'), findsOneWidget);

      Navigator.of(tester.element(find.byType(LibraryScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(LibraryScreen), findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.tap(find.text('الإعدادات'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      Navigator.of(tester.element(find.byType(SettingsScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsNothing);
    });

    testWidgets('opens athkar browsing from home', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final athkar = _FakeAthkarRepository();
      final bookmarks = _FakeBookmarksRepository([]);
      final notes = _FakeNotesRepository([]);
      final dependencies = AppDependencies(
        quranRepository: _FakeQuranRepository(),
        bookmarksRepository: bookmarks,
        notesRepository: notes,
        readingProgressRepository: _FakeReadingProgressRepository(42),
        settingsRepository: SharedPreferencesSettingsRepository(
          await SharedPreferences.getInstance(),
        ),
        athkarRepository: athkar,
      );
      addTearDown(() async {
        await dependencies.dispose();
        await bookmarks.dispose();
        await notes.dispose();
      });

      await tester.pumpWidget(
        QuranApp(
          dependencies: dependencies,
          initialPreferences: const ReaderPreferences(),
          initialPage: 42,
        ),
      );
      await tester.pump();

      await tester.tap(find.text('الأذكار'));
      await tester.pumpAndSettle();
      expect(find.text('أذكار الصباح والمساء'), findsOneWidget);

      await tester.tap(find.text('أذكار الصباح والمساء'));
      await tester.pumpAndSettle();
      expect(athkar.categoryRequests, [1]);
      expect(find.text('أذكار الاستيقاظ'), findsOneWidget);

      await tester.tap(find.text('أذكار الاستيقاظ'));
      await tester.pumpAndSettle();
      expect(athkar.chapterRequests, [101]);
      expect(
        find.text('الحمد لله الذي أحيانا بعدما أماتنا وإليه النشور'),
        findsOneWidget,
      );
      expect(find.text('رواه البخاري'), findsOneWidget);
    });

    testWidgets('opens tasbih from home and increments the counter', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final progress = _FakeReadingProgressRepository(42);
      final bookmarks = _FakeBookmarksRepository([]);
      final notes = _FakeNotesRepository([]);
      final dependencies = AppDependencies(
        quranRepository: _FakeQuranRepository(),
        bookmarksRepository: bookmarks,
        notesRepository: notes,
        readingProgressRepository: progress,
        settingsRepository: SharedPreferencesSettingsRepository(
          await SharedPreferences.getInstance(),
        ),
        athkarRepository: _FakeAthkarRepository(),
      );
      addTearDown(() async {
        await dependencies.dispose();
        await bookmarks.dispose();
        await notes.dispose();
      });

      await tester.pumpWidget(
        QuranApp(
          dependencies: dependencies,
          initialPreferences: const ReaderPreferences(),
          initialPage: 42,
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.tap(find.text('التسبيح'));
      await tester.pumpAndSettle();

      expect(find.byType(TasbihScreen), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('tasbih_count'))).data,
        '0',
      );

      await tester.tap(find.byKey(const Key('tasbih_counter')));
      await tester.pump();

      expect(
        tester.widget<Text>(find.byKey(const Key('tasbih_count'))).data,
        '1',
      );
    });

    testWidgets('opens the Qibla screen from home', (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final bookmarks = _FakeBookmarksRepository([]);
      final notes = _FakeNotesRepository([]);
      final dependencies = AppDependencies(
        quranRepository: _FakeQuranRepository(),
        bookmarksRepository: bookmarks,
        notesRepository: notes,
        readingProgressRepository: _FakeReadingProgressRepository(42),
        settingsRepository: SharedPreferencesSettingsRepository(
          await SharedPreferences.getInstance(),
        ),
        athkarRepository: _FakeAthkarRepository(),
      );
      addTearDown(() async {
        await dependencies.dispose();
        await bookmarks.dispose();
        await notes.dispose();
      });

      await tester.pumpWidget(
        QuranApp(
          dependencies: dependencies,
          initialPreferences: const ReaderPreferences(),
          initialPage: 42,
        ),
      );
      await tester.pump();
      await tester.tap(find.text('القبلة'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(QiblaScreen), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'القبلة'), findsOneWidget);
    });
  });

  group('SearchScreen', () {
    testWidgets('debounces, shows states, and opens a highlighted ayah', (
      tester,
    ) async {
      const ayah1 = AyahInfo(
        surah: 1,
        ayah: 1,
        textUthmani: 'بِسْمِ ٱللَّهِ',
        firstPage: 1,
      );
      const ayah2 = AyahInfo(
        surah: 2,
        ayah: 255,
        textUthmani: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ',
        firstPage: 42,
      );
      final repository = _FakeQuranRepository(
        searchHandler: (query, limit) async {
          if (query == 'لا') throw StateError('content database unavailable');
          if (query == 'لا يوجد') return const [];
          return [ayah1, ayah2];
        },
      );
      final host = await _pumpHost(
        tester,
        (_) => SearchScreen(quranRepository: repository),
      );

      final result = host.open<ReaderTarget>();
      await tester.pumpAndSettle();

      expect(find.text('ابحث في القرآن'), findsOneWidget);
      expect(
        find.text('اكتب كلمات عربية في الأعلى للعثور على كل آية تحتوي عليها.'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), 'الر');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(find.byType(TextField), ' الرحمن ');
      await tester.pump(const Duration(milliseconds: 200));
      expect(repository.searchQueries, isEmpty);

      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();
      expect(repository.searchQueries, ['الرحمن']);
      expect(find.text('عدد النتائج: 2'), findsOneWidget);
      expect(find.text('1:1'), findsOneWidget);
      expect(find.text('2:255'), findsOneWidget);

      await tester.tap(find.text('2:255'));
      await tester.pumpAndSettle();
      final target = await result;
      expect(target, isNotNull);
      expect(target!.page, 42);
      expect(target.highlight, const AyahRef(2, 255));

      final emptyResult = host.open<ReaderTarget>();
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'لا يوجد');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(find.text('لا توجد نتائج'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'لا');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(find.text('تعذر إكمال البحث'), findsOneWidget);
      expect(repository.searchQueries.last, 'لا');

      repository.searchHandler = (query, limit) async => [ayah1];
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pump();
      await tester.pump();
      expect(find.text('تعذر إكمال البحث'), findsNothing);
      expect(find.text('عدد النتائج: 1'), findsOneWidget);
      expect(find.text('1:1'), findsOneWidget);

      await tester.tap(find.byTooltip('مسح البحث'));
      await tester.pump();
      expect(find.text('ابحث في القرآن'), findsOneWidget);
      expect(find.text('1:1'), findsNothing);

      Navigator.of(tester.element(find.byType(SearchScreen))).pop();
      await tester.pumpAndSettle();
      expect(await emptyResult, isNull);
    });
  });

  group('IndexScreen', () {
    const surahs = [
      SurahInfo(
        number: 1,
        nameArabic: 'الفَاتِحَةِ',
        firstPage: 1,
        ayahCount: 7,
      ),
      SurahInfo(
        number: 2,
        nameArabic: 'البَقَرَةِ',
        firstPage: 2,
        ayahCount: 286,
      ),
    ];

    testWidgets('validates page jumps with Arabic digits and returns a page', (
      tester,
    ) async {
      final host = await _pumpHost(
        tester,
        (_) => IndexScreen(
          quranRepository: _FakeQuranRepository(surahs: surahs),
          currentPage: 5,
        ),
      );

      var result = host.open<int>();
      await tester.pumpAndSettle();
      expect(find.text('سورة 1'), findsOneWidget);
      expect(find.text('سورة 2'), findsOneWidget);
      expect(find.text('الفَاتِحَةِ'), findsOneWidget);
      expect(find.text('آياتها 286'), findsOneWidget);
      expect(find.text('الصفحة 2'), findsOneWidget);

      await tester.tap(find.byTooltip('الانتقال إلى صفحة'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '٦٠٥');
      await tester.tap(find.text('انتقال'));
      await tester.pump();
      expect(find.text('أدخل رقم صفحة من ١ إلى ٦٠٤.'), findsOneWidget);
      expect(find.text('الانتقال إلى صفحة'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '٤٢');
      await tester.tap(find.text('انتقال'));
      await tester.pumpAndSettle();
      expect(await result, 42);

      result = host.open<int>();
      await tester.pumpAndSettle();
      await tester.tap(find.text('البَقَرَةِ'));
      await tester.pumpAndSettle();
      expect(await result, 2);
    });

    testWidgets('shows an error with retry when surahs fail to load', (
      tester,
    ) async {
      var fail = true;
      final repository = _FakeQuranRepository(
        surahs: surahs,
        surahsLoader: () async {
          if (fail) throw StateError('index unavailable');
          return surahs;
        },
      );
      await tester.pumpWidget(
        _testApp(IndexScreen(quranRepository: repository, currentPage: 1)),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('تعذر تحميل فهرس السور'), findsOneWidget);

      fail = false;
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pump();
      await tester.pump();
      expect(find.text('تعذر تحميل فهرس السور'), findsNothing);
      expect(find.text('سورة 1'), findsOneWidget);
    });
  });

  group('SettingsScreen', () {
    testWidgets('queues saves and restores the last saved choice on failure', (
      tester,
    ) async {
      final calls = <ReaderPreferences>[];
      final completions = <Completer<void>>[];

      Future<void> onSave(ReaderPreferences preferences) {
        calls.add(preferences);
        final completion = Completer<void>();
        completions.add(completion);
        return completion.future;
      }

      await tester.pumpWidget(
        _testApp(
          SettingsScreen(
            preferences: const ReaderPreferences(),
            onSave: onSave,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('حول التطبيق'), findsNothing);
      expect(find.text('التراخيص والإشعارات'), findsNothing);

      Finder selected(String name) => find.descendant(
        of: find.byKey(ValueKey('theme_$name')),
        matching: find.byIcon(Icons.check_rounded),
      );

      expect(selected('sepia'), findsOneWidget);
      expect(selected('dark'), findsNothing);

      await tester.tap(find.text('داكن'));
      await tester.pump();
      expect(calls, hasLength(1));
      expect(calls.single.theme, ReaderThemeChoice.dark);
      expect(selected('dark'), findsOneWidget);
      expect(selected('sepia'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.text('فاتح'));
      await tester.pump();
      expect(calls, hasLength(1));
      expect(selected('light'), findsOneWidget);

      completions[0].complete();
      await tester.pump();
      await tester.pump();
      expect(calls, hasLength(2));
      expect(calls[1], const ReaderPreferences(theme: ReaderThemeChoice.light));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completions[1].completeError(StateError('disk full'));
      await tester.pump();
      await tester.pump();
      expect(
        find.text('تعذر حفظ الإعدادات. تمت استعادة اختياراتك السابقة.'),
        findsOneWidget,
      );
      expect(selected('dark'), findsOneWidget);
      expect(selected('light'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.tap(find.text('دافئ'));
      await tester.pump();
      expect(
        find.text('تعذر حفظ الإعدادات. تمت استعادة اختياراتك السابقة.'),
        findsNothing,
      );
      expect(calls, hasLength(3));
      expect(calls[2], const ReaderPreferences(theme: ReaderThemeChoice.sepia));

      completions[2].complete();
      await tester.pump();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(selected('sepia'), findsOneWidget);
    });

    testWidgets('saves edition and tajweed choices', (tester) async {
      final saved = <ReaderPreferences>[];
      await tester.pumpWidget(
        _testApp(
          SettingsScreen(
            preferences: const ReaderPreferences(),
            onSave: (preferences) async {
              saved.add(preferences);
            },
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('طبعة 1421هـ'));
      await tester.pump();
      await tester.pump();
      expect(saved.last.edition, MushafEdition.modern);

      await tester.tap(find.byType(SwitchListTile));
      await tester.pump();
      await tester.pump();
      expect(saved.last.tajweedEnabled, isTrue);
      expect(saved.last.edition, MushafEdition.modern);
      expect(saved.last.theme, ReaderThemeChoice.sepia);
    });
  });

  group('LibraryScreen', () {
    const surahs = [
      SurahInfo(
        number: 1,
        nameArabic: 'الفَاتِحَةِ',
        firstPage: 1,
        ayahCount: 7,
      ),
      SurahInfo(
        number: 2,
        nameArabic: 'البَقَرَةِ',
        firstPage: 2,
        ayahCount: 286,
      ),
    ];

    testWidgets('opens bookmarks and notes, then confirms and removes them', (
      tester,
    ) async {
      final bookmarks = _FakeBookmarksRepository([
        Bookmark(surah: 1, ayah: 1, page: 1, createdAt: DateTime(2026)),
      ]);
      final notes = _FakeNotesRepository([
        Note(
          surah: 1,
          ayah: 1,
          page: 3,
          body: 'تدبر',
          updatedAt: DateTime(2026),
        ),
      ]);
      addTearDown(() async {
        await bookmarks.dispose();
        await notes.dispose();
      });
      final host = await _pumpHost(
        tester,
        (_) => LibraryScreen(
          quranRepository: _FakeQuranRepository(surahs: surahs),
          bookmarksRepository: bookmarks,
          notesRepository: notes,
        ),
      );

      var result = host.open<ReaderTarget>();
      await tester.pumpAndSettle();
      expect(find.text('العلامات المرجعية والملاحظات'), findsOneWidget);
      expect(find.text('سورة الفَاتِحَةِ · آية 1'), findsOneWidget);
      expect(find.text('الصفحة 1'), findsOneWidget);

      await tester.tap(find.text('سورة الفَاتِحَةِ · آية 1'));
      await tester.pumpAndSettle();
      var target = await result;
      expect(target?.page, 1);
      expect(target?.highlight, const AyahRef(1, 1));

      result = host.open<ReaderTarget>();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('حذف العلامة المرجعية'));
      await tester.pumpAndSettle();
      expect(bookmarks.removed, [(1, 1)]);
      expect(find.text('لا توجد علامات مرجعية بعد'), findsOneWidget);

      await tester.tap(find.text('الملاحظات'));
      await tester.pumpAndSettle();
      expect(find.text('تدبر'), findsOneWidget);
      expect(find.text('الصفحة 3'), findsOneWidget);

      await tester.tap(find.text('تدبر'));
      await tester.pumpAndSettle();
      target = await result;
      expect(target?.page, 3);
      expect(target?.highlight, const AyahRef(1, 1));

      result = host.open<ReaderTarget>();
      await tester.pumpAndSettle();
      await tester.tap(find.text('الملاحظات'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('حذف الملاحظة'));
      await tester.pumpAndSettle();
      expect(find.text('حذف الملاحظة؟'), findsOneWidget);

      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
      expect(notes.deleted, isEmpty);
      expect(find.text('تدبر'), findsOneWidget);

      await tester.tap(find.byTooltip('حذف الملاحظة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حذف'));
      await tester.pumpAndSettle();
      expect(notes.deleted, [(1, 1)]);
      expect(find.text('لا توجد ملاحظات محفوظة'), findsOneWidget);

      Navigator.of(tester.element(find.byType(LibraryScreen))).pop();
      await tester.pumpAndSettle();
      expect(await result, isNull);
    });

    testWidgets(
      'shows page bookmarks newest first and opens and removes them',
      (tester) async {
        final bookmarks = _FakeBookmarksRepository(
          [],
          pageBookmarks: [
            PageBookmark(page: 5, createdAt: DateTime(2026, 1, 1)),
            PageBookmark(page: 42, createdAt: DateTime(2026, 1, 2)),
          ],
        );
        final notes = _FakeNotesRepository([]);
        addTearDown(() async {
          await bookmarks.dispose();
          await notes.dispose();
        });
        final host = await _pumpHost(
          tester,
          (_) => LibraryScreen(
            quranRepository: _FakeQuranRepository(surahs: surahs),
            bookmarksRepository: bookmarks,
            notesRepository: notes,
          ),
        );

        var result = host.open<ReaderTarget>();
        await tester.pumpAndSettle();
        expect(find.text('سورة البَقَرَةِ · الصفحة 42'), findsOneWidget);
        expect(find.text('سورة البَقَرَةِ · الصفحة 5'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('سورة البَقَرَةِ · الصفحة 42')).dy,
          lessThan(
            tester.getTopLeft(find.text('سورة البَقَرَةِ · الصفحة 5')).dy,
          ),
        );

        await tester.tap(find.text('سورة البَقَرَةِ · الصفحة 42'));
        await tester.pumpAndSettle();
        var target = await result;
        expect(target?.page, 42);
        expect(target?.highlight, isNull);

        result = host.open<ReaderTarget>();
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('حذف علامة الصفحة').first);
        await tester.pumpAndSettle();
        expect(bookmarks.removedPages, [42]);
        expect(find.text('سورة البَقَرَةِ · الصفحة 42'), findsNothing);
        expect(find.text('سورة البَقَرَةِ · الصفحة 5'), findsOneWidget);

        await tester.tap(find.byTooltip('حذف علامة الصفحة'));
        await tester.pumpAndSettle();
        expect(bookmarks.removedPages, [42, 5]);
        expect(find.text('لا توجد علامات مرجعية بعد'), findsOneWidget);

        Navigator.of(tester.element(find.byType(LibraryScreen))).pop();
        await tester.pumpAndSettle();
        expect(await result, isNull);
      },
    );

    testWidgets('lists every surah on a multi-surah page bookmark', (
      tester,
    ) async {
      final bookmarks = _FakeBookmarksRepository(
        [],
        pageBookmarks: [
          PageBookmark(page: 604, createdAt: DateTime(2026, 1, 1)),
        ],
      );
      final notes = _FakeNotesRepository([]);
      addTearDown(() async {
        await bookmarks.dispose();
        await notes.dispose();
      });
      final host = await _pumpHost(
        tester,
        (_) => LibraryScreen(
          quranRepository: _FakeQuranRepository(
            surahs: const [
              SurahInfo(
                number: 112,
                nameArabic: 'الإخلاص',
                firstPage: 604,
                ayahCount: 4,
              ),
              SurahInfo(
                number: 113,
                nameArabic: 'الفلق',
                firstPage: 604,
                ayahCount: 5,
              ),
              SurahInfo(
                number: 114,
                nameArabic: 'الناس',
                firstPage: 604,
                ayahCount: 6,
              ),
            ],
          ),
          bookmarksRepository: bookmarks,
          notesRepository: notes,
        ),
      );

      host.open<ReaderTarget>();
      await tester.pumpAndSettle();
      expect(
        find.text('سور الإخلاص، الفلق، الناس · الصفحة 604'),
        findsOneWidget,
      );
    });
  });

  group('AyahActionsSheet', () {
    const ayah = AyahInfo(
      surah: 1,
      ayah: 1,
      textUthmani: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
      firstPage: 1,
    );
    const surah = SurahInfo(
      number: 1,
      nameArabic: 'الفَاتِحَةِ',
      firstPage: 1,
      ayahCount: 7,
    );

    testWidgets('shows and hides the ayah tafsir on demand', (tester) async {
      final bookmarks = _FakeBookmarksRepository([]);
      addTearDown(bookmarks.dispose);

      await tester.pumpWidget(
        _testApp(
          Scaffold(
            body: AyahActionsSheet(
              surah: 1,
              ayah: 1,
              page: 1,
              quranRepository: _FakeQuranRepository(
                surahs: const [surah],
                ayah: ayah,
                tafsir: 'تفسير تجريبي للآية.',
              ),
              bookmarksRepository: bookmarks,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('سورة الفَاتِحَةِ'), findsOneWidget);
      expect(find.text('الآية ١ · الصفحة ١'), findsOneWidget);
      expect(find.text('التفسير تجريبي للآية.'), findsNothing);

      await tester.tap(find.text('عرض التفسير'));
      await tester.pumpAndSettle();

      expect(find.text('التفسير الميسر'), findsOneWidget);
      expect(find.text('تفسير تجريبي للآية.'), findsOneWidget);

      await tester.tap(find.text('إخفاء التفسير'));
      await tester.pumpAndSettle();

      expect(find.text('التفسير الميسر'), findsNothing);
      expect(find.text('التفسير تجريبي للآية.'), findsNothing);
    });

    testWidgets('does not offer adding or editing ayah notes', (tester) async {
      final bookmarks = _FakeBookmarksRepository([]);
      addTearDown(bookmarks.dispose);

      await tester.pumpWidget(
        _testApp(
          Scaffold(
            body: AyahActionsSheet(
              surah: 1,
              ayah: 1,
              page: 1,
              quranRepository: _FakeQuranRepository(ayah: ayah),
              bookmarksRepository: bookmarks,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('ملاحظة'), findsNothing);
    });

    testWidgets('reports missing tafsir', (tester) async {
      final bookmarks = _FakeBookmarksRepository([]);
      addTearDown(bookmarks.dispose);

      await tester.pumpWidget(
        _testApp(
          Scaffold(
            body: AyahActionsSheet(
              surah: 1,
              ayah: 1,
              page: 1,
              quranRepository: _FakeQuranRepository(ayah: ayah),
              bookmarksRepository: bookmarks,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('عرض التفسير'));
      await tester.pumpAndSettle();

      expect(find.text('التفسير غير متوفر لهذه الآية.'), findsOneWidget);
    });

    testWidgets('retries after tafsir load failure', (tester) async {
      final bookmarks = _FakeBookmarksRepository([]);
      addTearDown(bookmarks.dispose);
      var shouldFail = true;

      await tester.pumpWidget(
        _testApp(
          Scaffold(
            body: AyahActionsSheet(
              surah: 1,
              ayah: 1,
              page: 1,
              quranRepository: _FakeQuranRepository(
                ayah: ayah,
                tafsirLoader: (_, _) async {
                  if (shouldFail) throw Exception('tafsir unavailable');
                  return 'تفسير بعد إعادة المحاولة.';
                },
              ),
              bookmarksRepository: bookmarks,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('عرض التفسير'));
      await tester.pumpAndSettle();
      expect(find.text('تعذر تحميل التفسير.'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();

      expect(find.text('تفسير بعد إعادة المحاولة.'), findsOneWidget);
      expect(find.text('تعذر تحميل التفسير.'), findsNothing);
    });
  });
}

class _Host {
  _Host(this.tester, this.builder);

  final WidgetTester tester;
  final WidgetBuilder builder;
  late BuildContext _context;

  Future<T?> open<T>() {
    return Navigator.of(
      _context,
    ).push<T>(MaterialPageRoute<T>(builder: builder));
  }
}

Widget _testApp(Widget home) {
  return MaterialApp(
    locale: appLocale,
    supportedLocales: appSupportedLocales,
    localizationsDelegates: appLocalizationsDelegates,
    theme: buildAppTheme(ReaderThemeChoice.sepia),
    home: home,
  );
}

Future<void> _finishRouteTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

Future<_Host> _pumpHost(WidgetTester tester, WidgetBuilder builder) async {
  final host = _Host(tester, builder);
  await tester.pumpWidget(
    _testApp(
      Builder(
        builder: (context) {
          host._context = context;
          return const Scaffold(body: SizedBox.shrink());
        },
      ),
    ),
  );
  return host;
}

class _FakeQuranRepository implements QuranRepository {
  _FakeQuranRepository({
    this.surahs = const [],
    this.searchHandler,
    this.surahsLoader,
    this.ayah,
    this.tafsir,
    this.tafsirLoader,
  });

  final List<SurahInfo> surahs;
  Future<List<AyahInfo>> Function(String query, int limit)? searchHandler;
  final Future<List<SurahInfo>> Function()? surahsLoader;
  final AyahInfo? ayah;
  final String? tafsir;
  final Future<String?> Function(int surah, int ayah)? tafsirLoader;
  final List<String> searchQueries = [];

  @override
  Future<List<SurahInfo>> listSurahs() async {
    final loader = surahsLoader;
    if (loader != null) return loader();
    return surahs;
  }

  @override
  Future<SurahInfo?> findSurah(int number) async {
    for (final surah in surahs) {
      if (surah.number == number) return surah;
    }
    return null;
  }

  @override
  Future<AyahInfo?> findAyah(int surah, int ayah) async => this.ayah;

  @override
  Future<String?> tafsirForAyah(int surah, int ayah) {
    final loader = tafsirLoader;
    if (loader != null) return loader(surah, ayah);
    return Future.value(tafsir);
  }

  @override
  Future<List<SurahInfo>> surahsForPage(int page) async {
    final matches = surahs.where((surah) => surah.firstPage <= page).toList();
    if (matches.isEmpty) return const [];
    final latest = matches
        .map((surah) => surah.firstPage)
        .reduce((a, b) => a > b ? a : b);
    return matches.where((surah) => surah.firstPage == latest).toList();
  }

  @override
  Future<List<AyahInfo>> searchAyahs(String query, {int limit = 100}) {
    searchQueries.add(query);
    final handler = searchHandler;
    if (handler == null) return Future.value(const []);
    return handler(query, limit);
  }

  @override
  Future<List<int>> pagesForAyah(int surah, int ayah) async => const [];
}

class _FakeReadingProgressRepository implements ReadingProgressRepository {
  _FakeReadingProgressRepository(this.page);

  int? page;
  int loadCalls = 0;

  @override
  Future<int?> loadLastPage() async {
    loadCalls++;
    return page;
  }

  @override
  Future<void> saveLastPage(int page) async {
    this.page = page;
  }
}

class _FakeAthkarRepository implements AthkarRepository {
  final List<int> categoryRequests = [];
  final List<int> chapterRequests = [];

  @override
  Future<List<AthkarCategory>> listCategories() async {
    return const [AthkarCategory(id: 1, name: 'أذكار الصباح والمساء')];
  }

  @override
  Future<List<AthkarChapter>> listChapters(int categoryId) async {
    categoryRequests.add(categoryId);
    return const [
      AthkarChapter(
        id: 101,
        categoryId: 1,
        categoryName: 'أذكار الصباح والمساء',
        name: 'أذكار الاستيقاظ',
      ),
    ];
  }

  @override
  Future<List<AthkarItem>> listItems(int chapterId) async {
    chapterRequests.add(chapterId);
    return const [
      AthkarItem(
        id: 1001,
        chapterId: 101,
        text: 'الحمد لله الذي أحيانا بعدما أماتنا وإليه النشور',
        reference: 'رواه البخاري',
      ),
    ];
  }
}

class _FakeBookmarksRepository implements BookmarksRepository {
  _FakeBookmarksRepository(
    List<Bookmark> initial, {
    List<PageBookmark> pageBookmarks = const [],
  }) : _bookmarks = List.of(initial),
       _pageBookmarks = List.of(pageBookmarks);

  List<Bookmark> _bookmarks;
  List<PageBookmark> _pageBookmarks;
  final StreamController<List<Bookmark>> _changes =
      StreamController.broadcast();
  final StreamController<List<PageBookmark>> _pageChanges =
      StreamController.broadcast();
  final List<(int, int)> removed = [];
  final List<int> savedPages = [];
  final List<int> removedPages = [];

  @override
  Stream<List<Bookmark>> watchBookmarks() async* {
    yield List.unmodifiable(_bookmarks);
    yield* _changes.stream;
  }

  @override
  Future<bool> isBookmarked(int surah, int ayah) async {
    return _bookmarks.any((b) => b.surah == surah && b.ayah == ayah);
  }

  @override
  Future<void> saveBookmark(int surah, int ayah, int page) async {}

  @override
  Future<void> removeBookmark(int surah, int ayah) async {
    removed.add((surah, ayah));
    _bookmarks = _bookmarks
        .where((b) => b.surah != surah || b.ayah != ayah)
        .toList();
    _changes.add(List.unmodifiable(_bookmarks));
  }

  @override
  Stream<List<PageBookmark>> watchPageBookmarks() async* {
    yield List.unmodifiable(_pageBookmarks);
    yield* _pageChanges.stream;
  }

  @override
  Future<bool> isPageBookmarked(int page) async {
    return _pageBookmarks.any((b) => b.page == page);
  }

  @override
  Future<void> savePageBookmark(int page) async {
    savedPages.add(page);
    _pageBookmarks = [
      ..._pageBookmarks.where((b) => b.page != page),
      PageBookmark(page: page, createdAt: DateTime.now()),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _pageChanges.add(List.unmodifiable(_pageBookmarks));
  }

  @override
  Future<void> removePageBookmark(int page) async {
    removedPages.add(page);
    _pageBookmarks = _pageBookmarks.where((b) => b.page != page).toList();
    _pageChanges.add(List.unmodifiable(_pageBookmarks));
  }

  Future<void> dispose() async {
    await _changes.close();
    await _pageChanges.close();
  }
}

class _FakeNotesRepository implements NotesRepository {
  _FakeNotesRepository(List<Note> initial) : _notes = List.of(initial);

  List<Note> _notes;
  final StreamController<List<Note>> _changes = StreamController.broadcast();
  final List<(int, int)> deleted = [];

  @override
  Stream<List<Note>> watchNotes() async* {
    yield List.unmodifiable(_notes);
    yield* _changes.stream;
  }

  @override
  Future<Note?> findNote(int surah, int ayah) async => null;

  @override
  Future<void> saveNote(int surah, int ayah, int page, String body) async {}

  @override
  Future<void> deleteNote(int surah, int ayah) async {
    deleted.add((surah, ayah));
    _notes = _notes.where((n) => n.surah != surah || n.ayah != ayah).toList();
    _changes.add(List.unmodifiable(_notes));
  }

  Future<void> dispose() => _changes.close();
}
