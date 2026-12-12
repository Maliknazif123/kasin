// "Provider" adalah cara Riverpod membagikan satu objek ke semua layar.
// Di sini kita membagikan satu database untuk seluruh aplikasi.

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database/app_database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Jam sekarang. Dibuat provider supaya tes bisa memakai jam tertentu.
final jamProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Sumber acak untuk kocokan arisan. Dibuat provider supaya tes bisa memakai hasil tetap.
final acakProvider = Provider<Random>((ref) => Random.secure());
