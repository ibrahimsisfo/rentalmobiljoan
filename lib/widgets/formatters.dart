import 'package:material_ui/material_ui.dart';

class AppColors {
  static const navy = Color(0xFF0D1B2A);
  static const navyLight = Color(0xFF1B2F45);
  static const accent = Color(0xFF2E6BFF);
  static const softGrey = Color(0xFFF5F7FA);
  static const midGrey = Color(0xFFE6EAF0);
  static const textMuted = Color(0xFF6B7A8D);
  static const success = Color(0xFF2EAD6D);
  static const warning = Color(0xFFF0A500);
}

String formatRupiah(int amount) {
  final s = amount.toString();
  final buf = StringBuffer();
  int count = 0;
  for (int i = s.length - 1; i >= 0; i--) {
    buf.write(s[i]);
    count++;
    if (count % 3 == 0 && i != 0) buf.write('.');
  }
  return 'Rp ${buf.toString().split('').reversed.join()}';
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
];

String formatDate(DateTime d) {
  return '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';
}

String formatDateShort(DateTime d) {
  return '${d.day}/${d.month}/${d.year}';
}


