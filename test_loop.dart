void main() {
  final text = 'uang diterima 1 juta';
  
  final numRegex = RegExp(r'\d+(?:[.,]\d+)*');
  double amount = 0;
  for (final m in numRegex.allMatches(text)) {
    String raw = m.group(0)!;
    raw = raw.replaceAllMapped(RegExp(r'\.(?=\d{3}\b)'), (m) => '');
    raw = raw.replaceAll(',', '.');
    double val = double.tryParse(raw) ?? 0;

    final afterMatch = text.substring(m.end).trimLeft();
    if (afterMatch.startsWith(RegExp(r'^(ribu|rb|k)\b'))) {
      val *= 1000;
    } else if (afterMatch.startsWith(RegExp(r'^(juta|jt)\b'))) {
      val *= 1000000;
    } else if (afterMatch.startsWith(RegExp(r'^(miliar|milyar|m|b)\b'))) {
      val *= 1000000000;
    }

    if (val > amount && val < 100000000000) amount = val;
  }
  print(amount);
}
