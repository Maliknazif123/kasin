// Rekap bulanan ala "Wrapped": ringkasan yang enak di-screenshot.

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';

class Rekap {
  const Rekap({
    required this.bulan,
    required this.masuk,
    required this.keluar,
    required this.jumlahTransaksi,
    required this.jumlahPengeluaran,
    this.perubahanPersen,
    this.palingRajin,
    this.jumlahBayarPalingRajin = 0,
    this.pengeluaranTerbesar,
  });

  final DateTime bulan;
  final int masuk;
  final int keluar;
  final int jumlahTransaksi;
  final int jumlahPengeluaran;

  /// Perubahan pemasukan dibanding bulan lalu dalam persen. Null kalau bulan lalu kosong.
  final int? perubahanPersen;
  final AnggotaData? palingRajin;
  final int jumlahBayarPalingRajin;
  final TransaksiData? pengeluaranTerbesar;

  bool get kosong => jumlahTransaksi == 0;
}

bool _diBulan(DateTime t, DateTime bulan) => t.year == bulan.year && t.month == bulan.month;

Rekap hitungRekap(DateTime bulan, List<TransaksiData> semua, List<AnggotaData> anggota) {
  final ini = [for (final t in semua) if (_diBulan(t.tanggal, bulan)) t];
  final lalu = DateTime(bulan.year, bulan.month - 1);
  int jumlah(Iterable<TransaksiData> d, JenisTransaksi j) =>
      d.where((t) => t.jenis == j).fold(0, (a, t) => a + t.nominal);

  final masuk = jumlah(ini, JenisTransaksi.pemasukan);
  final masukLalu = jumlah(semua.where((t) => _diBulan(t.tanggal, lalu)), JenisTransaksi.pemasukan);

  final hitungBayar = <int, int>{};
  for (final t in ini) {
    if (t.anggotaId != null) hitungBayar[t.anggotaId!] = (hitungBayar[t.anggotaId!] ?? 0) + 1;
  }
  AnggotaData? rajin;
  var kaliRajin = 0;
  for (final a in anggota) {
    final n = hitungBayar[a.id] ?? 0;
    if (n > kaliRajin) {
      rajin = a;
      kaliRajin = n;
    }
  }

  final keluarList = ini.where((t) => t.jenis == JenisTransaksi.pengeluaran).toList()
    ..sort((a, b) => b.nominal.compareTo(a.nominal));

  return Rekap(
    bulan: DateTime(bulan.year, bulan.month),
    masuk: masuk,
    keluar: jumlah(ini, JenisTransaksi.pengeluaran),
    jumlahTransaksi: ini.length,
    jumlahPengeluaran: keluarList.length,
    perubahanPersen: masukLalu == 0 ? null : ((masuk - masukLalu) * 100 / masukLalu).round(),
    palingRajin: rajin,
    jumlahBayarPalingRajin: kaliRajin,
    pengeluaranTerbesar: keluarList.isEmpty ? null : keluarList.first,
  );
}

/// Judul kartu rekap yang santai.
String judulRekap(Rekap r, String namaGrup) {
  if (r.kosong) return 'Bulan ini masih sepi';
  if (r.masuk >= r.keluar) return '$namaGrup bulan ini kompak parah';
  return '$namaGrup lagi banyak belanja nih';
}

/// Teks rekap untuk dibagikan ke grup WhatsApp.
String teksRekap(Rekap r, String namaGrup, int saldo) {
  final b = StringBuffer('Rekap kas $namaGrup ${namaBulan(r.bulan)}\n')
    ..writeln('Masuk: ${rupiah(r.masuk)}')
    ..write('Keluar: ${rupiah(r.keluar)}');
  final besar = r.pengeluaranTerbesar;
  if (besar != null) b.write(' (terbesar: ${besar.catatan.isEmpty ? 'pengeluaran' : besar.catatan})');
  b.writeln();
  b.write('Saldo sekarang: ${rupiah(saldo)}');
  if (r.palingRajin != null) b.write('\nPaling rajin: ${r.palingRajin!.nama}');
  b.write('\nMakasih semuanya!');
  return b.toString();
}
