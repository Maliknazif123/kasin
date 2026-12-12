// Perhitungan murni untuk beranda: saldo, siapa yang sudah bayar, streak.
// Tidak menyentuh database supaya mudah dites.

import '../../../core/database/app_database.dart';
import '../../iuran/domain/periode.dart';

/// Saldo kas = saldo awal + semua pemasukan - semua pengeluaran.
int hitungSaldo(List<TransaksiData> semua, {int saldoAwal = 0}) {
  var saldo = saldoAwal;
  for (final t in semua) {
    saldo += t.jenis == JenisTransaksi.pemasukan ? t.nominal : -t.nominal;
  }
  return saldo;
}

/// Iuran yang sudah dibayar di periode [kunci], dikelompokkan per anggota.
Map<int, TransaksiData> iuranPeriode(List<TransaksiData> semua, String kunci) => {
  for (final t in semua)
    if (t.anggotaId != null && t.periode == kunci) t.anggotaId!: t,
};

/// Anggota yang wajib bayar di periode [kunci] (yang sudah bergabung).
List<AnggotaData> wajibBayar(List<AnggotaData> anggota, String kunci) =>
    [for (final a in anggota) if (a.sejak.compareTo(kunci) <= 0) a];

/// Anggota yang belum bayar di periode [kunci].
List<AnggotaData> belumBayar(List<AnggotaData> anggota, List<TransaksiData> semua, String kunci) {
  final sudah = iuranPeriode(semua, kunci);
  return [for (final a in wajibBayar(anggota, kunci)) if (!sudah.containsKey(a.id)) a];
}

/// Berapa periode berturut-turut semua anggota lunas.
///
/// Periode sekarang ikut dihitung kalau sudah lunas semua. Kalau belum,
/// hitungan dimulai dari periode sebelumnya, supaya streak tidak langsung
/// hilang di awal minggu baru.
int hitungStreak(List<AnggotaData> anggota, List<TransaksiData> semua, JenisPeriode jenis, DateTime sekarang) {
  if (anggota.isEmpty) return 0;
  bool lunas(String k) {
    final wajib = wajibBayar(anggota, k);
    return wajib.isNotEmpty && belumBayar(anggota, semua, k).isEmpty;
  }

  var kunci = kunciPeriode(sekarang, jenis);
  if (!lunas(kunci)) kunci = geserPeriode(kunci, jenis, -1);
  var n = 0;
  while (n < 520 && lunas(kunci)) {
    n++;
    kunci = geserPeriode(kunci, jenis, -1);
  }
  return n;
}

/// Persen target yang sudah tercapai (0-100).
int persenTarget(int saldo, int target) {
  if (target <= 0) return 0;
  return (saldo * 100 / target).round().clamp(0, 100);
}
