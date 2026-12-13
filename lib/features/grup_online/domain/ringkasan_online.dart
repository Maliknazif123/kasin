// Isi laporan yang diunggah ke Firebase dan dibaca halaman web anggota.
// Sengaja ringkas: hanya yang perlu dilihat anggota, tanpa nomor HP.

import 'dart:convert';
import 'dart:math';

import '../../avatar/domain/avatar.dart';

import '../../../core/database/app_database.dart';
import '../../beranda/domain/statistik.dart';
import '../../iuran/domain/periode.dart';
import '../../pengaturan/data/pengaturan_repository.dart';

/// Alamat halaman laporan untuk anggota (GitHub Pages dari folder docs/).
const alamatHalamanLaporan = 'https://maliknazif123.github.io/kaskuy/laporan/';

String linkLaporan(String kode) => '$alamatHalamanLaporan?k=$kode';

/// Tautan yang membuka aplikasi langsung ke layar gabung (dipakai halaman web).
String tautanAplikasi(String kode) => 'kaskuy://gabung?k=$kode';

/// Ambil kode grup dari teks: bisa kode saja, link halaman, atau tautan aplikasi.
String? bacaKodeGrup(String teks) {
  final t = teks.trim();
  final dariLink = RegExp(r'[?&]k=([a-z0-9]{6,40})').firstMatch(t);
  if (dariLink != null) return dariLink.group(1);
  final polos = t.toLowerCase().replaceAll(RegExp(r'[\s-]'), '');
  return RegExp(r'^[a-z0-9]{6,40}$').hasMatch(polos) ? polos : null;
}

/// Pesan undangan untuk dikirim ke grup WhatsApp.
String pesanUndangan(String namaGrup, String kode) =>
    'Yuk gabung grup kas *$namaGrup* di aplikasi Kaskuy 👋\n'
    'Cek siapa yang sudah bayar, lihat uang kas dipakai buat apa, dan konfirmasi bayar dari HP sendiri.\n\n'
    '${linkLaporan(kode)}\n\n'
    'Atau buka Kaskuy → Gabung grup → masukkan kode: *$kode*';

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
  List<UndianData> undian = const [],
  int? jadwalKocok,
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
    'kunciPeriode': periode,
    'anggota': [
      for (final a in anggota)
        {
          'id': a.id,
          'nama': a.nama,
          'warna': a.warna,
          'avatar': a.avatar,
          if (Avatar.dariKode(a.avatar) case final av?) 'svg': avatarSvg(av),
          'gabung': a.akun != null,
          if (a.bagian != 2) 'bagian': a.bagian,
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
    'jadwalKocok': ?jadwalKocok,
    // Pemenang arisan terbaru (cukup untuk satu putaran penuh), untuk banner
    // dan daftar "Sudah dapat" di HP anggota.
    'arisan': [
      for (final u in ([...undian]..sort((a, b) => b.id.compareTo(a.id))).take(60))
        {
          'anggotaId': u.anggotaId,
          'nama': namaAnggota[u.anggotaId] ?? '',
          'putaran': u.putaran,
          'nominal': u.nominal,
          'tanggal': u.tanggal.toIso8601String().substring(0, 10),
        },
    ],
    'diperbarui': sekarang.toUtc().toIso8601String(),
  };
}

String jsonRingkasan(Map<String, Object?> r) => jsonEncode(r);
