import '../../domain/entities/quran_entities.dart';

class ReaderTarget {
  const ReaderTarget({required this.page, this.highlight});

  final int page;
  final AyahRef? highlight;
}
