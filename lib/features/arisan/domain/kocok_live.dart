// Kocok arisan live: bendahara memutar roda, anggota yang membuka Kaskuy ikut
// melihat roda yang sama berputar dan berhenti di pemenang yang sama.
//
// Disimpan sebagai teks JSON di kolom "live" dokumen laporan/{kode}, jadi tidak
// perlu koleksi atau aturan Firestore baru. Anggota membacanya dengan polling
// singkat (hanya saat layar tonton terbuka), tetap aman di paket Spark gratis.

import 'dart:convert';
import 'dart:math';

/// Lama roda berputar sampai berhenti.
const durasiPutar = Duration(milliseconds: 4600);

/// Jeda hitung mundur sebelum roda mulai berputar (biar semua HP siap).
const jedaMulai = Duration(seconds: 4);

/// Siaran live dianggap basi setelah ini (bendahara lupa menutup).
const batasLive = Duration(minutes: 20);

/// Satu peserta di roda.
///
/// Satu irisan = satu nomor arisan. Nomor patungan berisi dua anggota.
class PesertaRoda {
  const PesertaRoda({required this.id, required this.nama, required this.warna, this.avatar, this.anggota = const []});

  /// Id irisan (unik di satu roda).
  final int id;
  final String nama;
  final int warna;
  final String? avatar;

  /// Id anggota pemilik nomor ini (dua orang kalau patungan).
  final List<int> anggota;

  Map<String, Object?> keJson() => {'id': id, 'nama': nama, 'warna': warna, 'avatar': avatar, 'anggota': anggota};

  static PesertaRoda dariJson(Map<String, dynamic> j) => PesertaRoda(
    id: j['id'] as int? ?? 0,
    nama: j['nama'] as String? ?? '',
    warna: j['warna'] as int? ?? 0xFFDDDDDD,
    avatar: j['avatar'] as String?,
    anggota: [for (final a in (j['anggota'] as List? ?? const [])) a as int],
  );
}

enum StatusLive { tunggu, putar, selesai, batal }

class KocokLive {
  const KocokLive({
    required this.sesi,
    required this.ronde,
    required this.status,
    required this.putaran,
    required this.nominal,
    required this.peserta,
    required this.dibuat,
    this.mulai,
    this.pemenangId,
    this.geser = 0,
  });

  /// Id acak satu sesi kocok (sejak bendahara membuka layar kocok).
  final int sesi;

  /// Naik setiap "Kocok ulang", supaya HP anggota memutar ulang rodanya.
  final int ronde;
  final StatusLive status;
  final int putaran;
  final int nominal;
  final List<PesertaRoda> peserta;

  /// Waktu (jam server, UTC) roda mulai berputar.
  final DateTime? mulai;
  final int? pemenangId;

  /// Posisi jarum di dalam irisan pemenang, -0.5..0.5. Sama di semua HP.
  final double geser;
  final DateTime dibuat;

  int get indeksPemenang => peserta.indexWhere((p) => p.id == pemenangId);
  PesertaRoda? get pemenang => indeksPemenang < 0 ? null : peserta[indeksPemenang];

  /// Masih layak ditonton (belum batal dan belum basi).
  bool aktifPada(DateTime jamServer) =>
      status != StatusLive.batal && jamServer.difference(dibuat) < batasLive && peserta.isNotEmpty;

  KocokLive salin({StatusLive? status, int? ronde, DateTime? mulai, int? pemenangId, double? geser}) => KocokLive(
    sesi: sesi,
    ronde: ronde ?? this.ronde,
    status: status ?? this.status,
    putaran: putaran,
    nominal: nominal,
    peserta: peserta,
    dibuat: dibuat,
    mulai: mulai ?? this.mulai,
    pemenangId: pemenangId ?? this.pemenangId,
    geser: geser ?? this.geser,
  );

  String keJson() => jsonEncode({
    'sesi': sesi,
    'ronde': ronde,
    'status': status.name,
    'putaran': putaran,
    'nominal': nominal,
    'peserta': [for (final p in peserta) p.keJson()],
    'dibuat': dibuat.toUtc().toIso8601String(),
    'mulai': mulai?.toUtc().toIso8601String(),
    'pemenang': pemenangId,
    'geser': geser,
  });

  static KocokLive? dariJson(Object? teks) {
    if (teks is! String || teks.isEmpty) return null;
    try {
      final j = jsonDecode(teks) as Map<String, dynamic>;
      return KocokLive(
        sesi: j['sesi'] as int? ?? 0,
        ronde: j['ronde'] as int? ?? 0,
        status: StatusLive.values.firstWhere((s) => s.name == j['status'], orElse: () => StatusLive.batal),
        putaran: j['putaran'] as int? ?? 1,
        nominal: j['nominal'] as int? ?? 0,
        peserta: [for (final p in (j['peserta'] as List? ?? const [])) PesertaRoda.dariJson(p as Map<String, dynamic>)],
        dibuat: DateTime.tryParse(j['dibuat'] as String? ?? '') ?? DateTime(2000),
        mulai: DateTime.tryParse(j['mulai'] as String? ?? ''),
        pemenangId: j['pemenang'] as int?,
        geser: (j['geser'] as num?)?.toDouble() ?? 0,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Sudut akhir roda (mod 2π) supaya irisan [indeks] berhenti di bawah jarum.
/// Rumusnya sama di HP bendahara dan anggota, jadi hasilnya pasti sama.
double sudutAkhir(int indeks, int jumlah, double geser) {
  final sapuan = 2 * pi / jumlah;
  return -(indeks + 0.5) * sapuan + geser * sapuan * 0.6;
}
