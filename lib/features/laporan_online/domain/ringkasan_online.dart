// Isi laporan yang diunggah ke Firebase dan dibaca halaman web anggota.
// Sengaja ringkas: hanya yang perlu dilihat anggota, tanpa nomor HP.

import 'dart:math';

import '../../../core/database/app_database.dart';
import '../../beranda/domain/statistik.dart';
import '../../iuran/domain/periode.dart';
import '../../pengaturan/data/pengaturan_repository.dart';

/// Alamat halaman laporan untuk anggota (GitHub Pages dari folder docs/).
const alamatHalamanLaporan = 'https://maliknazif123.github.io/kasin/laporan/';

String linkLaporan(String kode) => '$alamatHalamanLaporan?k=$kode';

/// Kode acak 12 huruf/angka. Susah ditebak, jadi hanya yang punya link bisa membuka.
String buatKodeLaporan([Random? acak]) {
  const huruf = 'abcdefghijkmnpqrstuvwxyz23456789';
  final r = acak ?? Random.secure();
  return List.generate(12, (_) => huruf[r.nextInt(huruf.length)]).join();
}

/// Banyak periode terakhir yang ditampilkan di tabel iuran.
const jumlahPeriodeOnline = 4;

Map<String, Object?> buatRingkasanOnline({
  required InfoGrup grup,
  required List<AnggotaData> anggota,
  required List<TransaksiData> semua,
  required DateTime sekarang,
}) {
  final jenis = grup.periode;
  final kini = kunciPeriode(sekarang, jenis);
  final periode = [for (var i = jumlahPeriodeOnline - 1; i >= 0; i--) geserPeriode(kini, jenis, -i)];
  final bayar = {for (final k in periode) k: iuranPeriode(semua, k)};
  final saldo = hitungSaldo(semua, saldoAwal: grup.saldoAwal);
  final awalBulan = DateTime(sekarang.year, sekarang.month);
  int jumlahBulanIni(JenisTransaksi j) => semua
      .where((t) => t.jenis == j && !t.tanggal.isBefore(awalBulan))
      .fold(0, (a, t) => a + t.nominal);
  final terbaru = [...semua]
    ..sort((a, b) => b.tanggal.compareTo(a.tanggal) != 0 ? b.tanggal.compareTo(a.tanggal) : b.id.compareTo(a.id));
  final namaAnggota = {for (final a in anggota) a.id: a.nama};
  final belum = belumBayar(anggota, semua, kini).length;

  return {
    'versi': 1,
    'grup': grup.nama,
    'periode': jenis.name,
    'iuran': grup.iuran,
    'saldo': saldo,
    'namaTarget': grup.namaTarget,
    'target': grup.target,
    'persenTarget': persenTarget(saldo, grup.target),
    'masukBulanIni': jumlahBulanIni(JenisTransaksi.pemasukan),
    'keluarBulanIni': jumlahBulanIni(JenisTransaksi.pengeluaran),
    'belumBayar': belum,
    'streak': hitungStreak(anggota, semua, jenis, sekarang),
    'labelPeriode': [for (final k in periode) labelPeriode(k, jenis)],
    'anggota': [
      for (final a in anggota)
        {
          'nama': a.nama,
          'warna': a.warna,
          // 1 lunas, 0 belum, null belum wajib (anggota baru).
          'iuran': [
            for (final k in periode)
              if (a.sejak.compareTo(k) > 0) null else (bayar[k]!.containsKey(a.id) ? 1 : 0),
          ],
        },
    ],
    'transaksi': [
      for (final t in terbaru.take(20))
        {
          'tanggal': t.tanggal.toIso8601String().substring(0, 10),
          'jenis': t.jenis == JenisTransaksi.pemasukan ? 'masuk' : 'keluar',
          'nominal': t.nominal,
          'catatan': t.anggotaId != null && t.periode != null
              ? 'Iuran ${namaAnggota[t.anggotaId] ?? ''}'.trim()
              : t.catatan,
        },
    ],
    'diperbarui': sekarang.toUtc().toIso8601String(),
  };
}
