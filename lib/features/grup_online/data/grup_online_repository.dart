// Sisi bendahara: grup online di Firestore.
//
// Data utama tetap di HP bendahara. Yang dikirim ke server:
// - laporan/{kode}: ringkasan JSON (saldo, status iuran, avatar, transaksi terbaru).
// - Anggota menulis sendiri laporan/{kode}/anggota/{uid} saat gabung, dan
//   laporan/{kode}/bayar/{id} saat menekan "Aku sudah bayar".
// Bendahara menarik keduanya: anggota baru otomatis masuk daftar, pengajuan bayar
// tinggal diterima atau ditolak.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/online/firebase_rest.dart';
import '../../anggota/data/anggota_repository.dart';
import '../../arisan/domain/kocok_live.dart';
import '../../iuran/domain/periode.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../../transaksi/data/transaksi_repository.dart';
import '../domain/pengajuan.dart';
import '../domain/ringkasan_online.dart';

class GrupOnlineRepository {
  GrupOnlineRepository(this._fb, this._pengaturan, this._anggota, this._transaksi);
  final FirebaseRest _fb;
  final PengaturanRepository _pengaturan;
  final AnggotaRepository _anggota;
  final TransaksiRepository _transaksi;

  static const kunciKode = 'online_kode';
  static const kunciTerakhir = 'online_terakhir';

  Stream<String?> pantauKode() => _pengaturan.pantau(kunciKode);
  Stream<String?> pantauTerakhir() => _pengaturan.pantau(kunciTerakhir);
  Future<String?> kode() => _pengaturan.baca(kunciKode);

  /// Unggah ringkasan terbaru. Kode grup baru hanya dibuat kalau [buatBaru]
  /// (tombol "Aktifkan grup online"); sinkron otomatis tidak boleh
  /// menghidupkan lagi grup yang sudah dimatikan.
  Future<String> unggah(Map<String, Object?> ringkasan, DateTime sekarang, {bool buatBaru = false}) async {
    final ada = await _pengaturan.baca(kunciKode);
    if (ada == null && !buatBaru) throw const GrupOnlineMati();
    final masuk = await _fb.masuk();
    final kode = ada ?? buatKodeLaporan();
    // Hanya tiga kolom ini yang ditimpa, supaya kolom "live" (kocok arisan) tidak hilang.
    await _fb.tulis('laporan/$kode', {
      'pemilik': masuk.uid,
      'isi': jsonRingkasan(ringkasan),
      'diperbarui': sekarang,
    }, hanya: true);
    await _pengaturan.simpan(kunciKode, kode);
    await _pengaturan.simpan(kunciTerakhir, sekarang.toIso8601String());
    return kode;
  }

  /// Siarkan keadaan kocok arisan live ke HP anggota.
  Future<void> siarkanLive(KocokLive live) async {
    final kode = await _pengaturan.baca(kunciKode);
    if (kode == null) return;
    await _fb.ubah('laporan/$kode', {'live': live.keJson()});
  }

  /// Jam server (UTC) untuk menentukan kapan roda mulai berputar.
  DateTime jamServer() => _fb.jamServer();

  /// Tarik akun anggota yang gabung, lalu cocokkan dengan daftar anggota di HP.
  /// Anggota yang mendaftar dengan nama baru otomatis ditambahkan.
  /// Mengembalikan true kalau ada yang berubah (perlu unggah ulang ringkasan).
  Future<bool> tarikAnggota({required List<AnggotaData> lokal, required String sejakBaru}) async {
    final kode = await _pengaturan.baca(kunciKode);
    if (kode == null) return false;
    final akun = [for (final d in await _fb.daftar('laporan/$kode/anggota')) AkunAnggota.dariData(d.id, d.data)];
    final perId = {for (final a in lokal) a.id: a};
    var berubah = false;
    for (final k in akun) {
      final a = k.anggotaId == null ? null : perId[k.anggotaId];
      if (a != null) {
        if (a.akun != k.uid || (k.avatar != null && a.avatar != k.avatar)) {
          await _anggota.hubungkanAkun(a.id, k.uid, avatar: k.avatar);
          berubah = true;
        }
        continue;
      }
      // Nama baru (atau anggotanya sudah dihapus bendahara): tambahkan otomatis,
      // kecuali akun ini sudah terhubung ke anggota lain.
      if (lokal.any((x) => x.akun == k.uid) || k.nama.isEmpty) continue;
      final nama = k.nama.length > 40 ? k.nama.substring(0, 40) : k.nama;
      final id = await _anggota.tambah(nama, sejak: sejakBaru, avatar: k.avatar, akun: k.uid);
      await _fb.ubah('laporan/$kode/anggota/${k.uid}', {'anggotaId': id});
      berubah = true;
    }
    // Akun yang sudah keluar grup: lepas tandanya.
    final uidAda = {for (final k in akun) k.uid};
    for (final a in lokal) {
      if (a.akun != null && !uidAda.contains(a.akun)) {
        await _anggota.hubungkanAkun(a.id, null);
        berubah = true;
      }
    }
    return berubah;
  }

  Future<List<Pengajuan>> pengajuanMenunggu() async {
    final kode = await _pengaturan.baca(kunciKode);
    if (kode == null) return const [];
    final hasil = [
      for (final d in await _fb.cari('laporan/$kode', 'bayar', 'status', StatusPengajuan.menunggu.name))
        Pengajuan.dariData(d.id, d.data),
    ]..sort((a, b) => a.dibuat.compareTo(b.dibuat));
    return hasil;
  }

  /// Terima pengajuan: catat iurannya di HP, lalu tandai diterima di server.
  /// Foto bukti dihapus dari server supaya kuota gratis tetap lega.
  Future<void> terima(Pengajuan p, {required AnggotaData anggota, required JenisPeriode jenis, required DateTime sekarang}) async {
    final kode = await _pengaturan.baca(kunciKode);
    await _transaksi.bayarIuran(anggota: anggota, kunci: p.periode, jenis: jenis, nominal: p.nominal, sekarang: sekarang);
    await _fb.ubah('laporan/$kode/bayar/${p.id}', {'status': StatusPengajuan.diterima.name, 'bukti': ''});
  }

  Future<void> tolak(Pengajuan p, String alasan) async {
    final kode = await _pengaturan.baca(kunciKode);
    await _fb.ubah('laporan/$kode/bayar/${p.id}', {
      'status': StatusPengajuan.ditolak.name,
      'alasan': alasan.trim(),
      'bukti': '',
    });
  }

  /// Keluarkan akun anggota dari grup online (data anggotanya di HP tetap ada).
  Future<void> putuskan(AnggotaData a) async {
    final kode = await _pengaturan.baca(kunciKode);
    if (kode != null && a.akun != null) await _fb.hapus('laporan/$kode/anggota/${a.akun}');
    await _anggota.hubungkanAkun(a.id, null);
  }

  /// Matikan grup online: hapus semua data di server. Link lama tidak bisa dibuka.
  Future<void> matikan() async {
    final kode = await _pengaturan.baca(kunciKode);
    if (kode != null) {
      for (final koleksi in ['anggota', 'bayar']) {
        for (final d in await _fb.daftar('laporan/$kode/$koleksi')) {
          await _fb.hapus('laporan/$kode/$koleksi/${d.id}');
        }
      }
      await _fb.hapus('laporan/$kode');
    }
    for (final a in await _anggota.pantauSemua().first) {
      if (a.akun != null) await _anggota.hubungkanAkun(a.id, null);
    }
    await _pengaturan.hapus(kunciKode);
    await _pengaturan.hapus(kunciTerakhir);
  }
}

final grupOnlineRepositoryProvider = Provider(
  (ref) => GrupOnlineRepository(
    ref.watch(firebaseRestProvider),
    ref.watch(pengaturanRepositoryProvider),
    ref.watch(anggotaRepositoryProvider),
    ref.watch(transaksiRepositoryProvider),
  ),
);

final kodeGrupProvider = StreamProvider<String?>((ref) => ref.watch(grupOnlineRepositoryProvider).pantauKode());
final terakhirUnggahProvider = StreamProvider<String?>((ref) => ref.watch(grupOnlineRepositoryProvider).pantauTerakhir());

/// Grup online sedang dimatikan, jadi tidak ada yang diunggah.
class GrupOnlineMati implements Exception {
  const GrupOnlineMati();
  @override
  String toString() => 'Grup online sedang dimatikan';
}
