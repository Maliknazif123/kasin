// Jadwal kocok arisan (opsional): bendahara memilih tanggal tiap bulan,
// aplikasi mengingatkan sehari sebelumnya dan di hari H.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../pengaturan/data/pengaturan_repository.dart';

const kunciJadwalKocok = 'arisan_tanggal';

/// Tanggal kocok tiap bulan (1-28), null kalau tanpa jadwal.
final jadwalKocokProvider = StreamProvider<int?>(
  (ref) => ref.watch(pengaturanRepositoryProvider).pantau(kunciJadwalKocok).map((v) => int.tryParse(v ?? '')),
);

enum PengingatKocok { besok, hariIni }

/// Pengingat untuk hari ini, atau null kalau bukan H-1 / hari H.
PengingatKocok? pengingatKocok(int? tanggal, DateTime kini) {
  if (tanggal == null) return null;
  if (kini.day == tanggal) return PengingatKocok.hariIni;
  if (DateTime(kini.year, kini.month, kini.day + 1).day == tanggal) return PengingatKocok.besok;
  return null;
}
