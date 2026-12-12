// Data laporan kas satu bulan, dipakai untuk PDF dan Excel.

import '../../../core/database/app_database.dart';
import '../../beranda/domain/statistik.dart';
import '../../iuran/domain/periode.dart';

/// Kunci periode iuran yang termasuk bulan [bulan].
/// Mingguan: minggu yang hari Seninnya jatuh di bulan itu.
List<String> periodeDalamBulan(DateTime bulan, JenisPeriode jenis) {
  if (jenis == JenisPeriode.bulanan) return [kunciPeriode(bulan, jenis)];
  final hasil = <String>[];
  var k = kunciPeriode(DateTime(bulan.year, bulan.month), jenis);
  if (awalPeriode(k).month != bulan.month) k = geserPeriode(k, jenis, 1);
  while (awalPeriode(k).month == bulan.month && awalPeriode(k).year == bulan.year) {
    hasil.add(k);
    k = geserPeriode(k, jenis, 1);
  }
  return hasil;
}

class BarisIuran {
  const BarisIuran(this.anggota, this.lunas);
  final AnggotaData anggota;

  /// Satu nilai per periode: true lunas, false belum, null belum wajib (anggota baru).
  final List<bool?> lunas;

  int get jumlahLunas => lunas.where((l) => l == true).length;
}

class Laporan {
  const Laporan({
    required this.bulan,
    required this.periode,
    required this.iuran,
    required this.transaksi,
    required this.masuk,
    required this.keluar,
    required this.saldoAwalBulan,
    required this.saldoAkhir,
  });

  final DateTime bulan;
  final List<String> periode;
  final List<BarisIuran> iuran;

  /// Transaksi bulan ini, urut tanggal naik.
  final List<TransaksiData> transaksi;
  final int masuk;
  final int keluar;
  final int saldoAwalBulan;
  final int saldoAkhir;
}

Laporan buatLaporan({
  required DateTime bulan,
  required JenisPeriode jenis,
  required List<AnggotaData> anggota,
  required List<TransaksiData> semua,
  required int saldoAwal,
}) {
  final awal = DateTime(bulan.year, bulan.month);
  final akhir = DateTime(bulan.year, bulan.month + 1);
  final ini = [for (final t in semua) if (!t.tanggal.isBefore(awal) && t.tanggal.isBefore(akhir)) t]
    ..sort((a, b) => a.tanggal.compareTo(b.tanggal) != 0 ? a.tanggal.compareTo(b.tanggal) : a.id.compareTo(b.id));
  final sebelum = [for (final t in semua) if (t.tanggal.isBefore(awal)) t];
  final periode = periodeDalamBulan(bulan, jenis);
  final bayar = {for (final k in periode) k: iuranPeriode(semua, k)};
  int jumlah(JenisTransaksi j) => ini.where((t) => t.jenis == j).fold(0, (a, t) => a + t.nominal);
  final saldoAwalBulan = hitungSaldo(sebelum, saldoAwal: saldoAwal);
  final masuk = jumlah(JenisTransaksi.pemasukan);
  final keluar = jumlah(JenisTransaksi.pengeluaran);
  return Laporan(
    bulan: awal,
    periode: periode,
    iuran: [
      for (final a in anggota)
        BarisIuran(a, [
          for (final k in periode)
            if (a.sejak.compareTo(k) > 0) null else bayar[k]!.containsKey(a.id),
        ]),
    ],
    transaksi: ini,
    masuk: masuk,
    keluar: keluar,
    saldoAwalBulan: saldoAwalBulan,
    saldoAkhir: saldoAwalBulan + masuk - keluar,
  );
}
