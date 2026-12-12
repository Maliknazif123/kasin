import 'dart:convert';

import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kasin/core/database/app_database.dart';
import 'package:kasin/features/cadangan/data/cadangan_repository.dart';
import 'package:kasin/features/iuran/domain/periode.dart';
import 'package:kasin/features/perkenalan/ui/mulai_page.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  final kini = DateTime(2026, 12, 12, 13, 30);

  test('backup lalu pulihkan di HP lain menghasilkan data yang sama', () async {
    final asal = AppDatabase.untukTes(NativeDatabase.memory());
    final baru = AppDatabase.untukTes(NativeDatabase.memory());
    addTearDown(asal.close);
    addTearDown(baru.close);
    await isiDataContoh(asal, kini);
    final isi = await CadanganRepository(asal).buatBackup(kini);
    await CadanganRepository(baru).pulihkan(isi);
    expect(await baru.select(baru.anggota).get(), await asal.select(asal.anggota).get());
    expect(await baru.select(baru.transaksi).get(), await asal.select(asal.transaksi).get());
    expect(await baru.select(baru.undian).get(), await asal.select(asal.undian).get());
    expect(await baru.select(baru.pengaturan).get(), await asal.select(asal.pengaturan).get());
  });

  test('file lain ditolak dan data lama tetap aman', () async {
    final db = AppDatabase.untukTes(NativeDatabase.memory());
    addTearDown(db.close);
    await isiDataContoh(db, kini);
    final sebelum = await db.select(db.transaksi).get();
    final repo = CadanganRepository(db);
    await expectLater(repo.pulihkan(utf8.encode('bukan json')), throwsA(isA<FormatException>()));
    await expectLater(repo.pulihkan(utf8.encode('{"aplikasi":"lain"}')), throwsA(isA<FormatException>()));
    expect(await db.select(db.transaksi).get(), sebelum);
  });

  test('ekspor Excel berisi lembar Ringkasan, Transaksi, dan Iuran', () async {
    final db = AppDatabase.untukTes(NativeDatabase.memory());
    addTearDown(db.close);
    await isiDataContoh(db, kini);
    final isi = await CadanganRepository(db).eksporExcel(jenis: JenisPeriode.mingguan, saldoAwal: 1800000, namaGrup: 'Kas XII');
    final excel = Excel.decodeBytes(isi);
    expect(excel.tables.keys, containsAll(['Ringkasan', 'Transaksi', 'Iuran']));
    expect(excel.tables.keys, isNot(contains('Sheet1')));
    // 1 baris judul + 21 iuran + 2 pengeluaran
    expect(excel.tables['Transaksi']!.maxRows, 24);
    // 1 baris judul + 6 anggota
    expect(excel.tables['Iuran']!.maxRows, 7);
  });
}
