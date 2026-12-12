// Mengunggah ringkasan kas ke Firestore supaya anggota bisa melihat lewat link.
//
// Pakai REST API (tanpa plugin Firebase) supaya aplikasi tetap ringan:
// 1. Masuk anonim lewat Identity Toolkit, simpan refresh token di HP.
// 2. Tulis dokumen laporan/{kode} berisi JSON ringkasan + uid pemilik.
// Aturan Firestore hanya mengizinkan pemilik menulis, dan siapa pun yang tahu
// kodenya boleh membaca satu dokumen itu (tidak bisa melihat daftar semua laporan).

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../pengaturan/data/pengaturan_repository.dart';
import '../domain/ringkasan_online.dart';
import 'firebase_konfigurasi.dart';

class GagalOnline implements Exception {
  GagalOnline(this.pesan);
  final String pesan;
  @override
  String toString() => pesan;
}

class LaporanOnlineRepository {
  LaporanOnlineRepository(this._pengaturan, this._http);
  final PengaturanRepository _pengaturan;
  final http.Client _http;

  static const kunciKode = 'online_kode';
  static const kunciUid = 'online_uid';
  static const kunciRefresh = 'online_refresh';
  static const kunciTerakhir = 'online_terakhir';

  static final _dokumen =
      'https://firestore.googleapis.com/v1/projects/$firebaseProjectId/databases/(default)/documents/laporan';

  Stream<String?> pantauKode() => _pengaturan.pantau(kunciKode);
  Stream<String?> pantauTerakhir() => _pengaturan.pantau(kunciTerakhir);

  Map<String, dynamic> _json(http.Response r) {
    final isi = r.body.isEmpty ? <String, dynamic>{} : jsonDecode(r.body) as Map<String, dynamic>;
    if (r.statusCode >= 300) {
      final pesan = (isi['error'] is Map ? isi['error']['message'] : null) ?? 'HTTP ${r.statusCode}';
      throw GagalOnline('Server menolak: $pesan');
    }
    return isi;
  }

  /// Token masuk yang masih berlaku. Membuat akun anonim baru kalau belum ada.
  Future<({String token, String uid})> _masuk() async {
    final refresh = await _pengaturan.baca(kunciRefresh);
    final uid = await _pengaturan.baca(kunciUid);
    if (refresh != null && uid != null) {
      final r = await _http.post(
        Uri.parse('https://securetoken.googleapis.com/v1/token?key=$firebaseApiKey'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'grant_type': 'refresh_token', 'refresh_token': refresh},
      );
      final isi = _json(r);
      await _pengaturan.simpan(kunciRefresh, isi['refresh_token'] as String);
      return (token: isi['id_token'] as String, uid: isi['user_id'] as String);
    }
    final r = await _http.post(
      Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$firebaseApiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'returnSecureToken': true}),
    );
    final isi = _json(r);
    await _pengaturan.simpan(kunciRefresh, isi['refreshToken'] as String);
    await _pengaturan.simpan(kunciUid, isi['localId'] as String);
    return (token: isi['idToken'] as String, uid: isi['localId'] as String);
  }

  /// Unggah ringkasan terbaru. Membuat kode link baru kalau belum ada.
  /// Mengembalikan kode laporan.
  Future<String> unggah(Map<String, Object?> ringkasan, DateTime sekarang) async {
    try {
      final masuk = await _masuk();
      final kode = await _pengaturan.baca(kunciKode) ?? buatKodeLaporan();
      final r = await _http.patch(
        Uri.parse('$_dokumen/$kode?key=$firebaseApiKey'),
        headers: {'Authorization': 'Bearer ${masuk.token}', 'Content-Type': 'application/json'},
        body: jsonEncode({
          'fields': {
            'pemilik': {'stringValue': masuk.uid},
            'isi': {'stringValue': jsonEncode(ringkasan)},
            'diperbarui': {'timestampValue': sekarang.toUtc().toIso8601String()},
          },
        }),
      );
      _json(r);
      await _pengaturan.simpan(kunciKode, kode);
      await _pengaturan.simpan(kunciTerakhir, sekarang.toIso8601String());
      return kode;
    } on GagalOnline {
      rethrow;
    } catch (e) {
      throw GagalOnline('Tidak bisa terhubung. Cek koneksi internet lalu coba lagi.');
    }
  }

  /// Hapus laporan dari server. Link lama tidak bisa dibuka lagi.
  Future<void> matikan() async {
    final kode = await _pengaturan.baca(kunciKode);
    if (kode != null) {
      try {
        final masuk = await _masuk();
        final r = await _http.delete(
          Uri.parse('$_dokumen/$kode?key=$firebaseApiKey'),
          headers: {'Authorization': 'Bearer ${masuk.token}'},
        );
        _json(r);
      } on GagalOnline {
        rethrow;
      } catch (e) {
        throw GagalOnline('Tidak bisa terhubung. Cek koneksi internet lalu coba lagi.');
      }
    }
    await _pengaturan.hapus(kunciKode);
    await _pengaturan.hapus(kunciTerakhir);
  }
}

final httpClientProvider = Provider<http.Client>((ref) {
  final c = http.Client();
  ref.onDispose(c.close);
  return c;
});

final laporanOnlineRepositoryProvider = Provider(
  (ref) => LaporanOnlineRepository(ref.watch(pengaturanRepositoryProvider), ref.watch(httpClientProvider)),
);

final kodeLaporanProvider = StreamProvider<String?>((ref) => ref.watch(laporanOnlineRepositoryProvider).pantauKode());
final terakhirUnggahProvider =
    StreamProvider<String?>((ref) => ref.watch(laporanOnlineRepositoryProvider).pantauTerakhir());
