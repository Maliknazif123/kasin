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

/// Anggota [a] wajib bayar di periode [kunci]: sudah bergabung dan belum keluar.
bool wajibPada(AnggotaData a, String kunci) =>
    a.sejak.compareTo(kunci) <= 0 && (a.keluar == null || kunci.compareTo(a.keluar!) < 0);

/// Anggota yang masih aktif (belum keluar) di periode [kunci].
bool aktifPada(AnggotaData a, String kunci) => a.keluar == null || kunci.compareTo(a.keluar!) < 0;

/// Anggota yang wajib bayar di periode [kunci] (yang sudah bergabung dan belum keluar).
List<AnggotaData> wajibBayar(List<AnggotaData> anggota, String kunci) =>
    [for (final a in anggota) if (wajibPada(a, kunci)) a];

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

/// Status satu periode di kalender streak.
enum StatusStreak {
  /// Semua anggota yang wajib sudah lunas.
  lunas,

  /// Ada yang belum bayar (periode yang sudah lewat).
  bolong,

  /// Periode sekarang, belum lunas semua (masih bisa dikejar).
  berjalan,

  /// Belum ada anggota yang wajib bayar.
  kosong,
}

typedef PeriodeStreak = ({String kunci, StatusStreak status, int lunas, int wajib});

/// Riwayat periode dari anggota pertama bergabung sampai sekarang (paling
/// banyak [maks] periode terakhir), urut dari yang terlama.
List<PeriodeStreak> kalenderStreak(
  List<AnggotaData> anggota,
  List<TransaksiData> semua,
  JenisPeriode jenis,
  DateTime sekarang, {
  int maks = 52,
}) {
  if (anggota.isEmpty) return const [];
  final kini = kunciPeriode(sekarang, jenis);
  final awal = anggota.map((a) => a.sejak).reduce((x, y) => x.compareTo(y) <= 0 ? x : y);
  final hasil = <PeriodeStreak>[];
  var k = kini;
  while (hasil.length < maks && k.compareTo(awal) >= 0) {
    final wajib = wajibBayar(anggota, k);
    final belum = belumBayar(anggota, semua, k).length;
    final status = wajib.isEmpty
        ? StatusStreak.kosong
        : belum == 0
        ? StatusStreak.lunas
        : k == kini
        ? StatusStreak.berjalan
        : StatusStreak.bolong;
    hasil.add((kunci: k, status: status, lunas: wajib.length - belum, wajib: wajib.length));
    k = geserPeriode(k, jenis, -1);
  }
  return hasil.reversed.toList();
}

/// Streak terpanjang yang pernah dicapai di [kalender].
int streakTerpanjang(List<PeriodeStreak> kalender) {
  var best = 0, n = 0;
  for (final p in kalender) {
    if (p.status == StatusStreak.lunas) {
      n++;
      if (n > best) best = n;
    } else if (p.status != StatusStreak.berjalan) {
      n = 0;
    }
  }
  return best;
}
