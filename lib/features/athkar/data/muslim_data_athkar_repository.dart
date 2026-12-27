import 'package:muslim_data_flutter/muslim_data_flutter.dart';

import '../domain/entities/athkar_entities.dart';
import '../domain/repositories/athkar_repository.dart';

class MuslimDataAthkarRepository implements AthkarRepository {
  MuslimDataAthkarRepository({MuslimRepository? repository})
    : _repository = repository ?? MuslimRepository();

  final MuslimRepository _repository;

  static const _language = Language.ar;

  static const _categoryNames = {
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

  static String displayCategoryName(int id, String fallback) {
    return _categoryNames[id] ?? fallback;
  }

  @override
  Future<List<AthkarCategory>> listCategories() async {
    final categories = await _repository.getAzkarCategories(
      language: _language,
    );
    return [
      for (final category in categories)
        AthkarCategory(
          id: category.id,
          name: displayCategoryName(category.id, category.name),
        ),
    ];
  }

  @override
  Future<List<AthkarChapter>> listChapters(int categoryId) async {
    final chapters = await _repository.getAzkarChapters(
      language: _language,
      categoryId: categoryId,
    );
    return [
      for (final chapter in chapters)
        AthkarChapter(
          id: chapter.id,
          categoryId: chapter.categoryId,
          categoryName: displayCategoryName(categoryId, chapter.categoryName),
          name: chapter.name,
        ),
    ];
  }

  @override
  Future<List<AthkarItem>> listItems(int chapterId) async {
    final items = await _repository.getAzkarItems(
      language: _language,
      chapterId: chapterId,
    );
    return [
      for (final item in items)
        AthkarItem(
          id: item.id,
          chapterId: item.chapterId,
          text: item.item,
          reference: item.reference,
        ),
    ];
  }
}
