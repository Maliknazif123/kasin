import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/providers.dart';
import '../../iuran/domain/periode.dart';

/// Semua urusan baca/tulis catatan uang masuk & keluar.
class TransaksiRepository {
  TransaksiRepository(this._db);
  final AppDatabase _db;

  /// Semua transaksi, terbaru di atas.
  Stream<List<TransaksiData>> pantauSemua() => (_db.select(_db.transaksi)
        ..orderBy([(t) => OrderingTerm.desc(t.tanggal), (t) => OrderingTerm.desc(t.id)]))
      .watch();

  Future<int> tambah({
    required JenisTransaksi jenis,
    required int nominal,
    String catatan = '',
    required DateTime tanggal,
  }) => _db
      .into(_db.transaksi)
      .insert(
        TransaksiCompanion.insert(jenis: jenis, nominal: nominal, catatan: Value(catatan.trim()), tanggal: hariSaja(tanggal)),
      );

  /// Tandai [anggota] sudah bayar iuran periode [kunci].
  ///
  /// Tanggal bayar = hari ini kalau periode yang sedang berjalan; kalau
  /// mencatat periode lain (misal minggu lalu), pakai tanggal awal periode itu.
  Future<int> bayarIuran({
    required AnggotaData anggota,
    required String kunci,
    required JenisPeriode jenis,
    required int nominal,
    required DateTime sekarang,
  }) async {
    final sudah = await (_db.select(
      _db.transaksi,
    )..where((t) => t.anggotaId.equals(anggota.id) & t.periode.equals(kunci))).getSingleOrNull();
    if (sudah != null) return sudah.id;
    final hariIni = hariSaja(sekarang);
    final tanggal = kunci == kunciPeriode(sekarang, jenis) ? hariIni : awalPeriode(kunci);
    return _db
        .into(_db.transaksi)
        .insert(
          TransaksiCompanion.insert(
            jenis: JenisTransaksi.pemasukan,
            nominal: nominal,
            catatan: Value('Iuran ${anggota.nama}'),
            tanggal: tanggal.isAfter(hariIni) ? hariIni : tanggal,
            anggotaId: Value(anggota.id),
            periode: Value(kunci),
          ),
        );
  }

  /// Batalkan iuran [anggotaId] untuk periode [kunci].
  Future<void> batalIuran({required int anggotaId, required String kunci}) =>
      (_db.delete(_db.transaksi)..where((t) => t.anggotaId.equals(anggotaId) & t.periode.equals(kunci))).go();

  Future<void> hapus(int id) => (_db.delete(_db.transaksi)..where((t) => t.id.equals(id))).go();

  /// Kembalikan transaksi yang baru dihapus (tombol Batal).
  Future<void> pulihkan(TransaksiData t) => _db.into(_db.transaksi).insert(t);
}

final transaksiRepositoryProvider = Provider((ref) => TransaksiRepository(ref.watch(databaseProvider)));

final transaksiProvider = StreamProvider<List<TransaksiData>>(
  (ref) => ref.watch(transaksiRepositoryProvider).pantauSemua(),
);
