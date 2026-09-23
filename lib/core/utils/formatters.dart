import 'package:intl/intl.dart';

/// Format angka & tanggal gaya Indonesia (titik ribuan, koma desimal).
class Fmt {
  Fmt._();

  static final _rp = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  static String rupiah(num? v) => _rp.format(v ?? 0);

  /// NAB/unit 4 desimal: 2.210,7235
  static String nav(num? v) => NumberFormat('#,##0.0000', 'id_ID').format(v ?? 0);

  static String units(num? v) => NumberFormat('#,##0.0000', 'id_ID').format(v ?? 0);

  /// Persen bertanda: +0,01% / -1,09%
  static String pct(num? v, {int digits = 2}) {
    final x = (v ?? 0).toDouble();
    final s = NumberFormat('0.${'0' * digits}', 'id_ID').format(x.abs());
    return '${x > 0 ? '+' : x < 0 ? '-' : ''}$s%';
  }

  /// Nilai besar ringkas: Rp 25,67 M
  static String compactRupiah(num? v) {
    final x = (v ?? 0).toDouble();
    String f(double d, String u) => 'Rp ${NumberFormat('#,##0.00', 'id_ID').format(d)} $u';
    if (x >= 1e12) return f(x / 1e12, 'T');
    if (x >= 1e9) return f(x / 1e9, 'M');
    if (x >= 1e6) return f(x / 1e6, 'Jt');
    return rupiah(x);
  }

  static String ddmmyyyy(DateTime? d) =>
      d == null ? '-' : DateFormat('dd/MM/yyyy').format(d);

  static String longDate(DateTime? d) =>
      d == null ? '-' : '${d.day} ${_months[d.month - 1]} ${d.year}';

  /// Tanggal string API (ISO atau sudah terformat) → "22 Sep 2026".
  static String anyDate(String? s) {
    if (s == null || s.isEmpty) return '-';
    final d = DateTime.tryParse(s);
    return d == null ? s : longDate(d.toLocal());
  }

  /// Buang tag HTML sederhana dari konten artikel → teks paragraf.
  static String stripHtml(String? html) {
    if (html == null) return '';
    var s = html
        .replaceAll(RegExp(r'<\s*br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</\s*(p|div|h[1-6])\s*>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<\s*li[^>]*>', caseSensitive: false), '• ')
        .replaceAll(RegExp(r'</\s*li\s*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '');
    const entities = {
      '&nbsp;': ' ', '&amp;': '&', '&quot;': '"', '&#x27;': "'", '&#39;': "'",
      '&lt;': '<', '&gt;': '>', '&rsquo;': "'", '&lsquo;': "'", '&rdquo;': '"',
      '&ldquo;': '"', '&ndash;': '–', '&mdash;': '—',
    };
    entities.forEach((k, v) => s = s.replaceAll(k, v));
    return s.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  }
}
