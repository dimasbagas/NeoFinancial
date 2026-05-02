void main() {
  final texts = [
    'gaji 1 juta',
    'gaji 1,5 juta',
    'makan 50 ribu',
    'beli barang 1.500.000',
    'beli kucing 50',
    'bayar 2 jt',
    'bayar 2m',
    'bayar 2 m',
    'bayar 2.5jt'
  ];

  final numRegex = RegExp(r'(\d+(?:[.,]\d+)*)\s*(ribu|rb|k|juta|jt|miliar|milyar|m|b)?\b');
  
  for (final text in texts) {
    double amount = 0;
    for (final m in numRegex.allMatches(text)) {
      String raw = m.group(1)!;
      raw = raw.replaceAllMapped(RegExp(r'\.(?=\d{3}\b)'), (m) => '');
      raw = raw.replaceAll(',', '.');
      double val = double.tryParse(raw) ?? 0;

      final multiplier = m.group(2);
      if (multiplier != null) {
        if (RegExp(r'^(ribu|rb|k)$').hasMatch(multiplier)) {
          val *= 1000;
        } else if (RegExp(r'^(juta|jt)$').hasMatch(multiplier)) {
          val *= 1000000;
        } else if (RegExp(r'^(miliar|milyar|m|b)$').hasMatch(multiplier)) {
          val *= 1000000000;
        }
      }

      if (val > amount && val < 100000000000) amount = val;
    }
    print('"$text" => $amount');
  }
}
