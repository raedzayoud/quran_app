const String _arabicIndicDigits = '٠١٢٣٤٥٦٧٨٩';
const String _extendedArabicIndicDigits = '۰۱۲۳۴۵۶۷۸۹';

String foldArabicDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    final arabicIndex = _arabicIndicDigits.indexOf(char);
    if (arabicIndex >= 0) {
      buffer.write(arabicIndex);
      continue;
    }
    final extendedIndex = _extendedArabicIndicDigits.indexOf(char);
    buffer.write(extendedIndex >= 0 ? extendedIndex : char);
  }
  return buffer.toString();
}

String toArabicIndicDigits(int value) {
  return value.toString().split('').map((digit) {
    final index = int.tryParse(digit);
    return index == null ? digit : _arabicIndicDigits[index];
  }).join();
}
