// Pintu masuk database aplikasi.
//
// Setelah mengubah tables.dart, jalankan perintah ini untuk membuat ulang
// file app_database.g.dart:
//   dart run build_runner build

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Anggota, Transaksi, Undian, Pengaturan])
class AppDatabase extends _$AppDatabase {
  /// Database sungguhan, disimpan di memori HP sebagai file kasin.sqlite.
  ///
  /// Grup kedua dan seterusnya (multi-grup) memakai file sendiri, misalnya kasin-arisan.sqlite.
  AppDatabase({String nama = namaFile}) : super(
        driftDatabase(
          name: nama,
          // Versi browser (buat coba di laptop): SQLite jalan lewat WebAssembly.
          web: DriftWebOptions(sqlite3Wasm: Uri.parse('sqlite3.wasm'), driftWorker: Uri.parse('drift_worker.js')),
        ),
      );

  /// Untuk tes: database sementara di memori.
  AppDatabase.untukTes(super.executor);

  static const namaFile = 'kasin';

  /// Naikkan angka ini setiap kali struktur tabel berubah, lalu tambahkan
  /// langkah perpindahan di [migration].
  ///
  /// Riwayat versi:
  /// 1 = awal (anggota, transaksi, pengaturan)
  /// 2 = tambah tabel undian (arisan)
  /// 3 = anggota: kolom avatar dan akun (grup online)
  /// 4 = anggota: nomor WhatsApp
  /// 5 = anggota: bagian (nomor arisan setengah/satu/dobel)
  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, dari, ke) async {
      if (dari < 2) await m.createTable(undian);
      if (dari < 3) {
        await m.addColumn(anggota, anggota.avatar);
        await m.addColumn(anggota, anggota.akun);
      }
      if (dari < 4) {
        await m.addColumn(anggota, anggota.nomorWa);
      }
      if (dari < 5) {
        await m.addColumn(anggota, anggota.bagian);
      }
      if (dari < 6) {
        await m.addColumn(anggota, anggota.keluar);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Menghapus semua data (dipakai di menu "Hapus semua data").
  Future<void> hapusSemua() => transaction(() async {
    await delete(transaksi).go();
    await delete(undian).go();
    await delete(anggota).go();
    // Pengaturan umum (tema, tutorial, grup yang dibuka) tetap disimpan.
    await (delete(pengaturan)..where((p) => p.kunci.isNotIn(['tema', 'tutorial_dilihat', 'grup_aktif']))).go();
  });
}
