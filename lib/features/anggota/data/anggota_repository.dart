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
  Future<int> tambah(String nama, {required String sejak, String? avatar, String? akun}) async {
    final jumlah = await _db.anggota.count().getSingle();
    return _db
        .into(_db.anggota)
        .insert(
          AnggotaCompanion.insert(
            nama: nama.trim(),
            warna: warnaAvatar[jumlah % warnaAvatar.length].toARGB32(),
            urutan: Value(jumlah),
            sejak: sejak,
            avatar: Value(avatar),
            akun: Value(akun),
          ),
        );
  }

  Future<void> ubahNama(int id, String nama) =>
      (_db.update(_db.anggota)..where((a) => a.id.equals(id))).write(AnggotaCompanion(nama: Value(nama.trim())));

  Future<void> ubahNomorWa(int id, String? nomor) => (_db.update(_db.anggota)..where((a) => a.id.equals(id))).write(
    AnggotaCompanion(nomorWa: Value(nomor == null || nomor.trim().isEmpty ? null : nomor.trim())),
  );

  /// Jumlah nomor arisan dalam satuan setengah (1, 2, atau 4).
  Future<void> ubahBagian(int id, int bagian) =>
      (_db.update(_db.anggota)..where((a) => a.id.equals(id))).write(AnggotaCompanion(bagian: Value(bagian)));

  Future<void> ubahAvatar(int id, String? avatar) =>
      (_db.update(_db.anggota)..where((a) => a.id.equals(id))).write(AnggotaCompanion(avatar: Value(avatar)));

  /// Tandai anggota [id] sudah gabung lewat aplikasi dengan akun [akun].
  Future<void> hubungkanAkun(int id, String? akun, {String? avatar}) =>
      (_db.update(_db.anggota)..where((a) => a.id.equals(id))).write(
        AnggotaCompanion(akun: Value(akun), avatar: avatar == null ? const Value.absent() : Value(avatar)),
      );

  /// Tandai anggota keluar mulai periode [kunci] (riwayatnya tetap ada).
  /// Null = aktif lagi.
  Future<void> ubahKeluar(int id, String? kunci) =>
      (_db.update(_db.anggota)..where((a) => a.id.equals(id))).write(AnggotaCompanion(keluar: Value(kunci)));

  /// Hapus anggota. Iurannya tetap tercatat sebagai pemasukan.
  Future<void> hapus(int id) => (_db.delete(_db.anggota)..where((a) => a.id.equals(id))).go();

  /// Kembalikan anggota yang baru dihapus (tombol Batal).
  Future<void> pulihkan(AnggotaData a) => _db.into(_db.anggota).insert(a);
}

final anggotaRepositoryProvider = Provider((ref) => AnggotaRepository(ref.watch(dbAktifProvider)));

final anggotaProvider = StreamProvider<List<AnggotaData>>((ref) => ref.watch(anggotaRepositoryProvider).pantauSemua());
