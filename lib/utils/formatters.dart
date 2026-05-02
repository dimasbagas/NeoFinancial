import 'package:intl/intl.dart';

String formatRupiah(double amount) {
  final formatter = NumberFormat('#,###', 'id_ID');
  return 'Rp${formatter.format(amount).replaceAll(',', '.')}';
}

// Alias
String formatCurrency(double amount) => formatRupiah(amount);
