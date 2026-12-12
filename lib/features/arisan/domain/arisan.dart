// Aturan arisan: siapa yang masih berhak ikut kocokan di putaran ini.

import 'dart:math';

import '../../../core/database/app_database.dart';

/// Putaran yang sedang berjalan.
///
/// Kalau semua anggota sudah menang di putaran terakhir, putaran baru dimulai.
int putaranAktif(List<UndianData> undian, List<AnggotaData> anggota) {
  if (undian.isEmpty) return 1;
  final terakhir = undian.map((u) => u.putaran).reduce(max);
  final menang = {for (final u in undian) if (u.putaran == terakhir) u.anggotaId};
  final selesai = anggota.isNotEmpty && anggota.every((a) => menang.contains(a.id));
  return selesai ? terakhir + 1 : terakhir;
}

/// Pemenang di [putaran], urut dari yang pertama menang.
List<UndianData> pemenangPutaran(List<UndianData> undian, int putaran) =>
    [for (final u in undian) if (u.putaran == putaran) u]..sort((a, b) => a.tanggal.compareTo(b.tanggal) != 0
        ? a.tanggal.compareTo(b.tanggal)
        : a.id.compareTo(b.id));

/// Anggota yang belum menang di [putaran] (masih ikut kocokan).
List<AnggotaData> belumMenang(List<AnggotaData> anggota, List<UndianData> undian, int putaran) {
  final menang = {for (final u in undian) if (u.putaran == putaran) u.anggotaId};
  return [for (final a in anggota) if (!menang.contains(a.id)) a];
}

/// Pilih satu pemenang secara acak. [acak] bisa diganti saat tes.
AnggotaData kocok(List<AnggotaData> peserta, [Random? acak]) {
  if (peserta.isEmpty) throw StateError('Tidak ada peserta');
  return peserta[(acak ?? Random.secure()).nextInt(peserta.length)];
}

/// Uang arisan yang diterima pemenang: iuran x jumlah anggota.
int nominalArisan(int iuran, int jumlahAnggota) => iuran * jumlahAnggota;

/// Pesan pengumuman pemenang untuk grup WhatsApp.
String pesanPemenang({
  required String grup,
  required String pemenang,
  required int putaran,
  required int nominal,
  required List<String> sisa,
}) {
  final b = StringBuffer('Hasil kocokan arisan $grup (putaran $putaran)\n')
    ..write('Selamat $pemenang! Kamu dapat Rp${_ribuan(nominal)}.');
  if (sisa.isNotEmpty) b.write('\nYang belum dapat: ${sisa.join(', ')}');
  return b.toString();
}

String _ribuan(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
