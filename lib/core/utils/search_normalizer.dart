import 'arabic_digits.dart';

final RegExp _ignorableMarks = RegExp(
  r'[\p{M}\p{Cf}\u0640\u0621]',
  unicode: true,
);
final RegExp _alefVariants = RegExp('[\u0622\u0623\u0625\u0671\u0672\u0673]');
final RegExp _whitespace = RegExp(r'\s+');

String normalizeArabicSearch(String input) {
  var normalized = input.replaceAll(_ignorableMarks, '');
  normalized = normalized.replaceAll(_alefVariants, 'ا');
  normalized = normalized.replaceAll('\u0649', 'ي');
  normalized = normalized.replaceAll('\u0629', 'ه');
  normalized = normalized.replaceAll('\u0624', 'و');
  normalized = normalized.replaceAll('\u0626', 'ي');

  return foldArabicDigits(
    normalized,
  ).toLowerCase().split(_whitespace).where((part) => part.isNotEmpty).join(' ');
}
