import '../entities/athkar_entities.dart';

abstract interface class AthkarRepository {
  Future<List<AthkarCategory>> listCategories();

  Future<List<AthkarChapter>> listChapters(int categoryId);

  Future<List<AthkarItem>> listItems(int chapterId);
}
