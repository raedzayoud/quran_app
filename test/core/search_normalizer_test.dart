import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/utils/search_normalizer.dart';

void main() {
  group('normalizeArabicSearch', () {
    test('removes diacritics and Quranic marks', () {
      expect(
        normalizeArabicSearch('  بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ  '),
        'بسم الله الرحمن',
      );
    });

    test('folds alef, hamza, ta marbuta, and alef maqsura', () {
      expect(normalizeArabicSearch('إِنَّمَا'), 'انما');
      expect(normalizeArabicSearch('مُوسَىٰ'), 'موسي');
      expect(normalizeArabicSearch('الصَّلَاةُ'), 'الصلاه');
      expect(normalizeArabicSearch('قُرْآنٌ'), 'قران');
      expect(normalizeArabicSearch('الْأَرْضِ'), 'الارض');
      expect(normalizeArabicSearch('شَيْءٍ'), 'شي');
      expect(normalizeArabicSearch('يَٰٓأَيُّهَا'), 'يايها');
    });

    test('converts Arabic-Indic and Persian digits', () {
      expect(normalizeArabicSearch('١٢٣ ۴۵'), '123 45');
    });

    test('returns empty for blank or mark-only input', () {
      expect(normalizeArabicSearch('   '), '');
      expect(normalizeArabicSearch('\u064e\u0651\u0670'), '');
    });
  });
}
