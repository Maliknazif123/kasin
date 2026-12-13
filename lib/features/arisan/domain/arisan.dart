// Aturan arisan: siapa yang masih berhak ikut kocokan di putaran ini.

import 'dart:math';

import '../../../core/database/app_database.dart';

/// Satu nomor arisan di roda. Biasanya satu anggota; nomor setengah dipakai
/// patungan dua anggota. Anggota dobel punya dua nomor.
class NomorArisan {
  const NomorArisan(this.anggota);
  final List<AnggotaData> anggota;

  String get nama => anggota.map((a) => a.nama).join(' & ');
}

/// Banyak nomor dari bagian anggota (satuan setengah, lihat tabel Anggota).
int _nomorPenuh(AnggotaData a) => a.bagian >= 2 ? a.bagian ~/ 2 : 0;
bool _setengah(AnggotaData a) => a.bagian == 1;

/// Jumlah nomor dalam satu putaran (dua anggota setengah = satu nomor).
int jumlahNomor(List<AnggotaData> anggota) =>
    anggota.fold(0, (n, a) => n + _nomorPenuh(a)) + (anggota.where(_setengah).length + 1) ~/ 2;

/// Nomor yang belum keluar di [putaran], urut sesuai daftar anggota.
List<NomorArisan> nomorBelumMenang(List<AnggotaData> anggota, List<UndianData> undian, int putaran) {
  final menang = <int, int>{};
  for (final u in undian) {
    if (u.putaran == putaran) menang[u.anggotaId] = (menang[u.anggotaId] ?? 0) + 1;
  }
  final hasil = <NomorArisan>[];
  for (final a in anggota) {
    for (var i = (menang[a.id] ?? 0); i < _nomorPenuh(a); i++) {
      hasil.add(NomorArisan([a]));
    }
  }
  final setengah = [for (final a in anggota) if (_setengah(a) && (menang[a.id] ?? 0) == 0) a];
  for (var i = 0; i < setengah.length; i += 2) {
    hasil.add(NomorArisan(setengah.sublist(i, min(i + 2, setengah.length))));
  }
  return hasil;
}

/// Putaran yang sedang berjalan.
///
/// Kalau semua nomor sudah keluar di putaran terakhir, putaran baru dimulai.
int putaranAktif(List<UndianData> undian, List<AnggotaData> anggota) {
  if (undian.isEmpty) return 1;
  final terakhir = undian.map((u) => u.putaran).reduce(max);
  final selesai = anggota.isNotEmpty && nomorBelumMenang(anggota, undian, terakhir).isEmpty;
  return selesai ? terakhir + 1 : terakhir;
}

/// Iuran/setoran satu anggota sesuai jumlah nomornya.
int iuranAnggota(int iuran, int bagian) => iuran * bagian ~/ 2;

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
T kocok<T>(List<T> peserta, [Random? acak]) {
  if (peserta.isEmpty) throw StateError('Tidak ada peserta');
  return peserta[(acak ?? Random.secure()).nextInt(peserta.length)];
}

/// Uang arisan yang diterima satu nomor: setoran x jumlah nomor.
int nominalArisan(int iuran, int jumlahNomor) => iuran * jumlahNomor;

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

/// Jumlah nomor saat pemenang itu dikocok, dihitung dari uang yang dia terima.
/// Nomor patungan (setengah) menerima separuh, jadi dikali dua dulu.
int nomorSaatKocok({required int nominal, required int iuran, bool patungan = false}) =>
    iuran <= 0 ? 0 : ((patungan ? nominal * 2 : nominal) / iuran).round();

/// Catatan kecil kalau jumlah nomor waktu itu beda dengan sekarang
/// (misalnya ada anggota baru gabung di tengah putaran). Null kalau sama.
String? catatanNomorBerubah({
  required int nominal,
  required int iuran,
  required int jumlahSekarang,
  bool patungan = false,
}) {
  final dulu = nomorSaatKocok(nominal: nominal, iuran: iuran, patungan: patungan);
  if (dulu <= 0 || dulu == jumlahSekarang) return null;
  return 'waktu itu $dulu nomor';
}

/// Pesan WhatsApp saat ada anggota baru di grup arisan.
String pesanAnggotaBaruArisan({
  required String grup,
  required String nama,
  required int putaran,
  required int jumlahNomor,
  required int nominal,
  required List<({String nama, int nominal})> sudahDapat,
}) {
  final b = StringBuffer('Ada anggota baru di arisan $grup: $nama!\n')
    ..write('Sekarang ada $jumlahNomor nomor, jadi pemenang berikutnya dapat Rp${_ribuan(nominal)}.');
  if (sudahDapat.isNotEmpty) {
    b.write('\n\nYang sudah dapat di putaran $putaran:');
    for (final (i, p) in sudahDapat.indexed) {
      b.write('\n${i + 1}. ${p.nama} (Rp${_ribuan(p.nominal)})');
    }
    b.write('\nYang sudah dapat tetap sesuai jumlah nomor waktu dikocok.');
  }
  b.write('\n$nama ikut kocokan berikutnya.');
  return b.toString();
}
