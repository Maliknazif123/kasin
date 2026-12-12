import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/providers.dart';

/// Menyimpan hasil kocokan arisan.
class ArisanRepository {
  ArisanRepository(this._db);
  final AppDatabase _db;

  Stream<List<UndianData>> pantauSemua() =>
      (_db.select(_db.undian)..orderBy([(u) => OrderingTerm.asc(u.putaran), (u) => OrderingTerm.asc(u.id)])).watch();

  Future<int> simpanPemenang({
    required int anggotaId,
    required int putaran,
    required int nominal,
    required DateTime tanggal,
  }) => _db
      .into(_db.undian)
      .insert(
        UndianCompanion.insert(anggotaId: anggotaId, putaran: putaran, nominal: nominal, tanggal: hariSaja(tanggal)),
      );

  Future<void> hapus(int id) => (_db.delete(_db.undian)..where((u) => u.id.equals(id))).go();

  Future<void> pulihkan(UndianData u) => _db.into(_db.undian).insert(u);
}

final arisanRepositoryProvider = Provider((ref) => ArisanRepository(ref.watch(databaseProvider)));

final undianProvider = StreamProvider<List<UndianData>>((ref) => ref.watch(arisanRepositoryProvider).pantauSemua());
