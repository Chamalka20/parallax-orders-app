/// 3100 -> "3.1k", 234100 -> "234.1k", 1500000 -> "1.5M", 76 -> "76".
String compact(num v) {
  String trim(double x) {
    final s = x.toStringAsFixed(1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }

  if (v >= 1000000) return '${trim(v / 1000000)}M';
  if (v >= 1000) return '${trim(v / 1000)}k';
  return trim(v.toDouble());
}

/// "2023-06-08T20:28:00" -> "08/06/2023 20:28".
String dateTimeText(String iso) {
  final d = DateTime.parse(iso);
  String p(int n) => n.toString().padLeft(2, '0');
  return '${p(d.day)}/${p(d.month)}/${d.year} ${p(d.hour)}:${p(d.minute)}';
}
