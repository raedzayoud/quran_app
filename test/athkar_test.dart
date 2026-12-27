import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/app/app_locale.dart';
import 'package:quran/features/athkar/data/muslim_data_athkar_repository.dart';
import 'package:quran/features/athkar/domain/entities/athkar_entities.dart';
import 'package:quran/features/athkar/domain/repositories/athkar_repository.dart';
import 'package:quran/features/athkar/presentation/screens/athkar_categories_screen.dart';

void main() {
  group('Athkar screens', () {
    testWidgets('browses categories, chapters, and items', (tester) async {
      final repository = _FakeAthkarRepository();

      await tester.pumpWidget(
        _testApp(AthkarCategoriesScreen(repository: repository)),
      );
      await tester.pumpAndSettle();

      expect(find.text('أذكار الصباح والمساء'), findsOneWidget);

      await tester.tap(find.text('أذكار الصباح والمساء'));
      await tester.pumpAndSettle();

      expect(repository.categoryRequests, [1]);
      expect(find.text('أذكار الاستيقاظ'), findsOneWidget);

      await tester.tap(find.text('أذكار الاستيقاظ'));
      await tester.pumpAndSettle();

      expect(repository.chapterRequests, [101]);
      expect(
        find.text('الحمد لله الذي أحيانا بعدما أماتنا وإليه النشور'),
        findsOneWidget,
      );
      expect(find.text('رواه البخاري'), findsOneWidget);
    });

    testWidgets('retries after a load failure', (tester) async {
      var attempts = 0;
      final repository = _FakeAthkarRepository(
        categoriesLoader: () async {
          attempts++;
          if (attempts == 1) throw StateError('database unavailable');
          return const [AthkarCategory(id: 1, name: 'أذكار الصباح والمساء')];
        },
      );

      await tester.pumpWidget(
        _testApp(AthkarCategoriesScreen(repository: repository)),
      );
      await tester.pumpAndSettle();

      expect(find.text('تعذر تحميل الأذكار'), findsOneWidget);

      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();

      expect(find.text('أذكار الصباح والمساء'), findsOneWidget);
    });

    testWidgets('shows an empty state when no azkar are available', (
      tester,
    ) async {
      final repository = _FakeAthkarRepository(
        categoriesLoader: () async => const [],
      );

      await tester.pumpWidget(
        _testApp(AthkarCategoriesScreen(repository: repository)),
      );
      await tester.pumpAndSettle();

      expect(find.text('لا توجد أذكار متاحة'), findsOneWidget);
    });
  });

  test('uses clearer category names and preserves unknown ones', () {
    const expected = {
      1: 'أذكار اليوم والليلة',
      2: 'أذكار اللباس والبيت والأهل',
      3: 'أذكار الطعام والشراب',
      4: 'أذكار الفرح والحزن والخوف',
      5: 'أذكار السفر والتنقل',
      6: 'أذكار الوضوء والصلاة',
      7: 'أذكار التسبيح والاستغفار',
      8: 'أذكار الحج والعمرة',
      9: 'أذكار الآداب وحسن التعامل',
      10: 'أذكار الريح والمطر والأهلة',
      11: 'أذكار المريض والجنائز',
    };

    for (final entry in expected.entries) {
      expect(
        MuslimDataAthkarRepository.displayCategoryName(
          entry.key,
          'اسم احتياطي',
        ),
        entry.value,
      );
    }
    expect(
      MuslimDataAthkarRepository.displayCategoryName(99, 'اسم احتياطي'),
      'اسم احتياطي',
    );
  });
}

Widget _testApp(Widget home) {
  return MaterialApp(
    locale: appLocale,
    supportedLocales: appSupportedLocales,
    localizationsDelegates: appLocalizationsDelegates,
    home: home,
  );
}

class _FakeAthkarRepository implements AthkarRepository {
  _FakeAthkarRepository({this.categoriesLoader});

  final Future<List<AthkarCategory>> Function()? categoriesLoader;
  final List<int> categoryRequests = [];
  final List<int> chapterRequests = [];

  @override
  Future<List<AthkarCategory>> listCategories() async {
    final loader = categoriesLoader;
    if (loader != null) return loader();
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
