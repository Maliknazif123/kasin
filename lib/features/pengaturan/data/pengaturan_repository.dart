import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../iuran/domain/periode.dart';

/// Pengaturan grup: nama, iuran, periode, target, dan saldo awal.
class InfoGrup {
  const InfoGrup({
    required this.nama,
    required this.iuran,
    required this.periode,
    this.namaTarget = '',
    this.target = 0,
    this.saldoAwal = 0,
  });

  final String nama;
  final int iuran;
  final JenisPeriode periode;
  final String namaTarget;
  final int target;
  final int saldoAwal;
}

/// Menyimpan pengaturan kecil seperti tema dan info grup.
class PengaturanRepository {
  PengaturanRepository(this._db);
  final AppDatabase _db;

  static const kunciTema = 'tema';
  static const kunciNamaGrup = 'grup_nama';
  static const kunciIuran = 'grup_iuran';
  static const kunciPeriode = 'grup_periode';
  static const kunciNamaTarget = 'grup_nama_target';
  static const kunciTarget = 'grup_target';
  static const kunciSaldoAwal = 'grup_saldo_awal';

  Stream<String?> pantau(String kunci) =>
      (_db.select(_db.pengaturan)..where((p) => p.kunci.equals(kunci))).watchSingleOrNull().map((p) => p?.nilai);

  Future<String?> baca(String kunci) async =>
      (await (_db.select(_db.pengaturan)..where((p) => p.kunci.equals(kunci))).getSingleOrNull())?.nilai;

  Future<void> simpan(String kunci, String nilai) =>
      _db.into(_db.pengaturan).insertOnConflictUpdate(PengaturanCompanion.insert(kunci: kunci, nilai: nilai));

  Future<void> hapus(String kunci) =>
      (_db.delete(_db.pengaturan)..where((p) => p.kunci.equals(kunci))).go();

  /// Info grup, atau null kalau belum diisi (pengguna baru).
  Stream<InfoGrup?> pantauGrup() => _db.select(_db.pengaturan).watch().map((baris) {
    final m = {for (final b in baris) b.kunci: b.nilai};
    final nama = m[kunciNamaGrup];
    if (nama == null || nama.isEmpty) return null;
    return InfoGrup(
      nama: nama,
      iuran: int.tryParse(m[kunciIuran] ?? '') ?? 0,
      periode: JenisPeriode.dariNama(m[kunciPeriode]),
      namaTarget: m[kunciNamaTarget] ?? '',
      target: int.tryParse(m[kunciTarget] ?? '') ?? 0,
      saldoAwal: int.tryParse(m[kunciSaldoAwal] ?? '') ?? 0,
    );
  });

  Future<void> simpanGrup(InfoGrup g) => _db.transaction(() async {
    await simpan(kunciNamaGrup, g.nama.trim());
    await simpan(kunciIuran, '${g.iuran}');
    await simpan(kunciPeriode, g.periode.name);
    await simpan(kunciNamaTarget, g.namaTarget.trim());
    await simpan(kunciTarget, '${g.target}');
    await simpan(kunciSaldoAwal, '${g.saldoAwal}');
  });
}

/// Pengaturan grup yang sedang dibuka.
final pengaturanRepositoryProvider = Provider((ref) => PengaturanRepository(ref.watch(dbAktifProvider)));

/// Pengaturan umum di database induk (tema, tutorial, grup aktif).
final pengaturanIndukProvider = Provider((ref) => PengaturanRepository(ref.watch(databaseProvider)));

/// Mode tema: ikuti sistem, terang, atau gelap.
final modeTemaProvider = StreamProvider<ThemeMode>(
  (ref) => ref
      .watch(pengaturanIndukProvider)
      .pantau(PengaturanRepository.kunciTema)
      .map((nilai) => ThemeMode.values.firstWhere((m) => m.name == nilai, orElse: () => ThemeMode.system)),
);

/// Info grup (null = belum diisi, tampilkan layar mulai).
final grupProvider = StreamProvider<InfoGrup?>((ref) => ref.watch(pengaturanRepositoryProvider).pantauGrup());
