// Aturan periode iuran (mingguan atau bulanan).
//
// Setiap periode punya "kunci" berupa teks supaya mudah disimpan:
// - mingguan: tanggal hari Senin awal minggu, misalnya "2026-12-07"
// - bulanan : tahun dan bulan, misalnya "2026-12"

import 'package:intl/intl.dart';

enum JenisPeriode {
  mingguan('Mingguan', 'minggu'),
  bulanan('Bulanan', 'bulan');

  const JenisPeriode(this.label, this.satuan);
  final String label;

  /// Kata satuan untuk kalimat, misalnya "streak 3 minggu".
  final String satuan;

  static JenisPeriode dariNama(String? n) => values.firstWhere((p) => p.name == n, orElse: () => mingguan);
}

String _dua(int n) => n.toString().padLeft(2, '0');

/// Hari Senin di minggu tanggal [t].
DateTime senin(DateTime t) {
  final hari = DateTime(t.year, t.month, t.day);
  return hari.subtract(Duration(days: hari.weekday - DateTime.monday));
}

/// Kunci periode yang memuat tanggal [t].
String kunciPeriode(DateTime t, JenisPeriode jenis) {
  if (jenis == JenisPeriode.bulanan) return '${t.year}-${_dua(t.month)}';
  final s = senin(t);
  return '${s.year}-${_dua(s.month)}-${_dua(s.day)}';
}

/// Tanggal awal periode dari kuncinya.
DateTime awalPeriode(String kunci) {
  final b = kunci.split('-').map(int.parse).toList();
  return DateTime(b[0], b[1], b.length > 2 ? b[2] : 1);
}

/// Tanggal terakhir periode (hari terakhir minggu/bulan).
DateTime akhirPeriode(String kunci, JenisPeriode jenis) {
  final a = awalPeriode(kunci);
  return jenis == JenisPeriode.bulanan ? DateTime(a.year, a.month + 1, 0) : DateTime(a.year, a.month, a.day + 6);
}

/// Geser periode sebanyak [n] (negatif = mundur).
String geserPeriode(String kunci, JenisPeriode jenis, int n) {
  final a = awalPeriode(kunci);
  final hasil = jenis == JenisPeriode.bulanan ? DateTime(a.year, a.month + n) : DateTime(a.year, a.month, a.day + 7 * n);
  return kunciPeriode(hasil, jenis);
}

/// Nama periode untuk tampilan: "7–13 Des" atau "Desember 2026".
String labelPeriode(String kunci, JenisPeriode jenis) {
  final a = awalPeriode(kunci);
  if (jenis == JenisPeriode.bulanan) return DateFormat('MMMM y', 'id_ID').format(a);
  final b = akhirPeriode(kunci, jenis);
  final bulanB = DateFormat('MMM', 'id_ID').format(b);
  if (a.month == b.month) return '${a.day}–${b.day} $bulanB';
  return '${a.day} ${DateFormat('MMM', 'id_ID').format(a)}–${b.day} $bulanB';
}

/// "minggu ini", "bulan ini", atau label periodenya.
String sebutPeriode(String kunci, JenisPeriode jenis, DateTime sekarang) =>
    kunci == kunciPeriode(sekarang, jenis) ? '${jenis.satuan} ini' : labelPeriode(kunci, jenis);
