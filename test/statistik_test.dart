import 'package:flutter_test/flutter_test.dart';
import 'package:kasin/core/database/app_database.dart';
import 'package:kasin/features/beranda/domain/statistik.dart';
import 'package:kasin/features/iuran/domain/periode.dart';

AnggotaData orang(int id, {String sejak = '2000-01-03', String? keluar}) => AnggotaData(
  id: id,
  nama: 'A$id',
  warna: 0,
  urutan: id,
  sejak: sejak,
  keluar: keluar,
  dibuatPada: DateTime(2026),
  bagian: 2,
);

var _id = 0;
TransaksiData iuran(int anggota, String periode) => TransaksiData(
  id: ++_id,
  jenis: JenisTransaksi.pemasukan,
  nominal: 20000,
  catatan: '',
  tanggal: awalPeriode(periode),
  anggotaId: anggota,
  periode: periode,
  dibuatPada: DateTime(2026),
);

TransaksiData keluar(int nominal) => TransaksiData(
  id: ++_id,
  jenis: JenisTransaksi.pengeluaran,
  nominal: nominal,
  catatan: '',
  tanggal: DateTime(2026, 12, 1),
  dibuatPada: DateTime(2026),
);

void main() {
  const minggu = JenisPeriode.mingguan;
  final kini = DateTime(2026, 12, 12); // minggu 2026-12-07

  test('saldo = saldo awal + masuk - keluar', () {
    expect(hitungSaldo([iuran(1, '2026-12-07'), keluar(5000)], saldoAwal: 100000), 115000);
  });

  test('belum bayar hanya menghitung anggota yang sudah bergabung', () {
    final anggota = [orang(1), orang(2), orang(3, sejak: '2026-12-14')];
    final t = [iuran(1, '2026-12-07')];
    expect(belumBayar(anggota, t, '2026-12-07').map((a) => a.id), [2]);
  });

  test('streak menghitung periode lunas berturut-turut', () {
    final anggota = [orang(1), orang(2)];
    final t = [
      for (final p in ['2026-11-16', '2026-11-23', '2026-11-30']) ...[iuran(1, p), iuran(2, p)],
      iuran(1, '2026-12-07'), // minggu ini belum lunas semua
    ];
    expect(hitungStreak(anggota, t, minggu, kini), 3);
    // Begitu minggu ini lunas, streak ikut bertambah.
    expect(hitungStreak(anggota, [...t, iuran(2, '2026-12-07')], minggu, kini), 4);
  });

  test('anggota yang keluar tidak ditagih lagi, riwayatnya tetap', () {
    final anggota = [orang(1), orang(2, keluar: '2026-12-07')];
    final t = [iuran(1, '2026-11-30'), iuran(2, '2026-11-30'), iuran(1, '2026-12-07')];
    expect(belumBayar(anggota, t, '2026-11-30'), isEmpty);
    expect(wajibBayar(anggota, '2026-12-07').map((a) => a.id), [1]);
    expect(belumBayar(anggota, t, '2026-12-07'), isEmpty);
    expect(aktifPada(anggota[1], '2026-11-30'), isTrue);
    expect(aktifPada(anggota[1], '2026-12-14'), isFalse);
    expect(hitungStreak(anggota, t, minggu, kini), 2);
  });

  test('kalender streak menandai lunas, bolong, dan yang berjalan', () {
    final anggota = [orang(1, sejak: '2026-11-16'), orang(2, sejak: '2026-11-16')];
    final t = [
      iuran(1, '2026-11-16'), iuran(2, '2026-11-16'),
      iuran(1, '2026-11-23'), // bolong
      iuran(1, '2026-11-30'), iuran(2, '2026-11-30'),
      iuran(1, '2026-12-07'), // berjalan
    ];
    final k = kalenderStreak(anggota, t, minggu, kini);
    expect(k.map((p) => p.kunci), ['2026-11-16', '2026-11-23', '2026-11-30', '2026-12-07']);
    expect(k.map((p) => p.status), [StatusStreak.lunas, StatusStreak.bolong, StatusStreak.lunas, StatusStreak.berjalan]);
    expect(k[1].lunas, 1);
    expect(streakTerpanjang(k), 1);
  });

  test('anggota baru tidak memutus streak lama', () {
    final anggota = [orang(1), orang(2, sejak: '2026-12-07')];
    final t = [iuran(1, '2026-11-23'), iuran(1, '2026-11-30')];
    expect(hitungStreak(anggota, t, minggu, kini), 2);
  });

  test('persen target dibatasi 0-100', () {
    expect(persenTarget(2450000, 4000000), 61);
    expect(persenTarget(5000000, 4000000), 100);
    expect(persenTarget(-1, 4000000), 0);
    expect(persenTarget(1000, 0), 0);
  });
}
