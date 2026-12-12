// Format tanggal dalam bahasa Indonesia.

import 'package:intl/intl.dart';

/// 12 Des
String tanggalPendek(DateTime t) => DateFormat('d MMM', 'id_ID').format(t);

/// 12 Desember 2026
String tanggalPanjang(DateTime t) => DateFormat('d MMMM y', 'id_ID').format(t);

/// Desember 2026
String namaBulan(DateTime t) => DateFormat('MMMM y', 'id_ID').format(t);

/// Hanya tanggalnya, jam dibuang.
DateTime hariSaja(DateTime t) => DateTime(t.year, t.month, t.day);
