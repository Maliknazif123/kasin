// Ringkasan grup yang dibaca HP anggota (kebalikan dari buatRingkasanOnline).

import 'dart:convert';

class AnggotaRingkas {
  const AnggotaRingkas({
    required this.id,
    required this.nama,
    required this.warna,
    required this.avatar,
    required this.gabung,
    required this.iuran,
    this.bagian = 2,
  });
  final int id;
  final String nama;
  final int warna;
  final String? avatar;
  final bool gabung;

  /// Jumlah nomor arisan dalam satuan setengah (2 = satu nomor).
  final int bagian;

  /// Satu per periode di [RingkasanGrup.labelPeriode]: true lunas, false belum, null belum wajib.
  final List<bool?> iuran;
}

class TransaksiRingkas {
  const TransaksiRingkas({required this.tanggal, required this.masuk, required this.nominal, required this.catatan});
  final DateTime tanggal;
  final bool masuk;
  final int nominal;
  final String catatan;
}

class PemenangArisan {
  const PemenangArisan({
    required this.anggotaId,
    required this.nama,
    required this.putaran,
    required this.nominal,
    required this.tanggal,
  });
  final int anggotaId;
  final String nama;
  final int putaran;
  final int nominal;
  final DateTime tanggal;
}

class RingkasanGrup {
  const RingkasanGrup({
    required this.grup,
    required this.periode,
    required this.iuran,
    required this.saldo,
    required this.namaTarget,
    required this.target,
    required this.persenTarget,
    required this.masukBulanIni,
    required this.keluarBulanIni,
    required this.belumBayar,
    required this.streak,
    required this.labelPeriode,
    required this.kunciPeriode,
    required this.anggota,
    required this.transaksi,
    required this.diperbarui,
    this.pemenangArisan = const [],
    this.jadwalKocok,
  });

  final String grup;
  final String periode;
  final int iuran;
  final int saldo;
  final String namaTarget;
  final int target;
  final int persenTarget;
  final int masukBulanIni;
  final int keluarBulanIni;
  final int belumBayar;
  final int streak;
  final List<String> labelPeriode;

  /// Kunci periode (misal "2026-12-07") yang sejajar dengan [labelPeriode].
  final List<String> kunciPeriode;
  final List<AnggotaRingkas> anggota;
  final List<TransaksiRingkas> transaksi;
  final DateTime diperbarui;

  /// Pemenang arisan terbaru dulu.
  final List<PemenangArisan> pemenangArisan;

  /// Tanggal kocok arisan tiap bulan (opsional).
  final int? jadwalKocok;

  /// Jumlah nomor arisan sekarang (nomor setengah dipasangkan berdua).
  int get jumlahNomorArisan {
    final penuh = anggota.fold(0, (n, a) => n + (a.bagian >= 2 ? a.bagian ~/ 2 : 0));
    return penuh + (anggota.where((a) => a.bagian == 1).length + 1) ~/ 2;
  }

  String get satuan => periode == 'mingguan' ? 'minggu' : 'bulan';

  AnggotaRingkas? cariAnggota(int? id) {
    for (final a in anggota) {
      if (a.id == id) return a;
    }
    return null;
  }

  static RingkasanGrup dariJson(String teks) {
    final d = jsonDecode(teks) as Map<String, dynamic>;
    List<T> daftar<T>(String k, T Function(Map<String, dynamic>) f) => [
      for (final x in (d[k] as List? ?? const [])) f(x as Map<String, dynamic>),
    ];
    final label = [for (final l in (d['labelPeriode'] as List? ?? const [])) '$l'];
    return RingkasanGrup(
      grup: d['grup'] as String? ?? '',
      periode: d['periode'] as String? ?? 'bulanan',
      iuran: d['iuran'] as int? ?? 0,
      saldo: d['saldo'] as int? ?? 0,
      namaTarget: d['namaTarget'] as String? ?? '',
      target: d['target'] as int? ?? 0,
      persenTarget: d['persenTarget'] as int? ?? 0,
      masukBulanIni: d['masukBulanIni'] as int? ?? 0,
      keluarBulanIni: d['keluarBulanIni'] as int? ?? 0,
      belumBayar: d['belumBayar'] as int? ?? 0,
      streak: d['streak'] as int? ?? 0,
      labelPeriode: label,
      kunciPeriode: [for (final k in (d['kunciPeriode'] as List? ?? const [])) '$k'],
      anggota: daftar(
        'anggota',
        (a) => AnggotaRingkas(
          id: a['id'] as int? ?? 0,
          nama: a['nama'] as String? ?? '',
          warna: a['warna'] as int? ?? 0xFFDDDDDD,
          avatar: a['avatar'] as String?,
          gabung: a['gabung'] as bool? ?? false,
          bagian: a['bagian'] as int? ?? 2,
          iuran: [for (final v in (a['iuran'] as List? ?? const [])) v == null ? null : v == 1],
        ),
      ),
      transaksi: daftar(
        'transaksi',
        (t) => TransaksiRingkas(
          tanggal: DateTime.tryParse(t['tanggal'] as String? ?? '') ?? DateTime(2000),
          masuk: t['jenis'] == 'masuk',
          nominal: t['nominal'] as int? ?? 0,
          catatan: t['catatan'] as String? ?? '',
        ),
      ),
      diperbarui: DateTime.tryParse(d['diperbarui'] as String? ?? '')?.toLocal() ?? DateTime(2000),
      jadwalKocok: d['jadwalKocok'] as int?,
      pemenangArisan: daftar(
        'arisan',
        (a) => PemenangArisan(
          anggotaId: a['anggotaId'] as int? ?? 0,
          nama: a['nama'] as String? ?? '',
          putaran: a['putaran'] as int? ?? 1,
          nominal: a['nominal'] as int? ?? 0,
          tanggal: DateTime.tryParse(a['tanggal'] as String? ?? '') ?? DateTime(2000),
        ),
      ),
    );
  }
}
