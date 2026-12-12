// "Provider" adalah cara Riverpod membagikan satu objek ke semua layar.
// Di sini kita membagikan satu database untuk seluruh aplikasi.

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database/app_database.dart';

/// Database induk (file kasin.sqlite): grup pertama (grup kas) sekaligus tempat
/// pengaturan umum seperti tema dan grup mana yang sedang dibuka.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

// ---- Multi-grup ----
// Tiap grup punya file database sendiri. Gratis: grup kas (induk) + grup arisan.
// Grup tambahan nanti untuk premium.

const slotKas = 'kas';
const slotArisan = 'arisan';
const kunciSlotAktif = 'grup_aktif';

/// Membuka database untuk slot grup selain kas. Diganti saat tes.
final bukaDatabaseProvider = Provider<AppDatabase Function(String slot)>(
  (ref) => (slot) => AppDatabase(nama: '${AppDatabase.namaFile}-$slot'),
);

/// Slot grup yang sedang dibuka (disimpan di database induk).
final slotAktifProvider = StreamProvider<String>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.pengaturan)..where((p) => p.kunci.equals(kunciSlotAktif)))
      .watchSingleOrNull()
      .map((p) => p?.nilai ?? slotKas);
});

/// Database grup yang sedang dibuka. Semua repository data grup memakai ini.
final dbAktifProvider = Provider<AppDatabase>((ref) {
  final slot = ref.watch(slotAktifProvider).value ?? slotKas;
  if (slot == slotKas) return ref.watch(databaseProvider);
  final db = ref.watch(bukaDatabaseProvider)(slot);
  ref.onDispose(db.close);
  return db;
});

/// Jam sekarang. Dibuat provider supaya tes bisa memakai jam tertentu.
final jamProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Sumber acak untuk kocokan arisan. Dibuat provider supaya tes bisa memakai hasil tetap.
final acakProvider = Provider<Random>((ref) => Random.secure());
