class AthkarCategory {
  const AthkarCategory({required this.id, required this.name});

  final int id;
  final String name;
}

class AthkarChapter {
  const AthkarChapter({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.name,
  });

  final int id;
  final int categoryId;
  final String categoryName;
  final String name;
}

class AthkarItem {
  const AthkarItem({
    required this.id,
    required this.chapterId,
    required this.text,
    required this.reference,
  });

  final int id;
  final int chapterId;
  final String text;
  final String reference;
}
