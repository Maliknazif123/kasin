import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';

/// Semua urusan baca/tulis daftar anggota.
class AnggotaRepository {
  AnggotaRepository(this._db);
  final AppDatabase _db;

  Stream<List<AnggotaData>> pantauSemua() =>
      (_db.select(_db.anggota)..orderBy([(a) => OrderingTerm.asc(a.urutan), (a) => OrderingTerm.asc(a.id)])).watch();

  /// Tambah anggota. [sejak] = kunci periode pertama dia wajib bayar.
  Future<int> tambah(String nama, {required String sejak}) async {
    final jumlah = await _db.anggota.count().getSingle();
    return _db
        .into(_db.anggota)
        .insert(
          AnggotaCompanion.insert(
            nama: nama.trim(),
            warna: warnaAvatar[jumlah % warnaAvatar.length].toARGB32(),
            urutan: Value(jumlah),
            sejak: sejak,
          ),
        );
  }

  Future<void> ubahNama(int id, String nama) =>
      (_db.update(_db.anggota)..where((a) => a.id.equals(id))).write(AnggotaCompanion(nama: Value(nama.trim())));

  /// Hapus anggota. Iurannya tetap tercatat sebagai pemasukan.
  Future<void> hapus(int id) => (_db.delete(_db.anggota)..where((a) => a.id.equals(id))).go();

  /// Kembalikan anggota yang baru dihapus (tombol Batal).
  Future<void> pulihkan(AnggotaData a) => _db.into(_db.anggota).insert(a);
}

final anggotaRepositoryProvider = Provider((ref) => AnggotaRepository(ref.watch(databaseProvider)));

final anggotaProvider = StreamProvider<List<AnggotaData>>((ref) => ref.watch(anggotaRepositoryProvider).pantauSemua());
