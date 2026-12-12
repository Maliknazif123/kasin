// Backup & pulihkan seluruh data, serta ekspor ke Excel.
//
// - Backup: file .json berisi semua data. Simpan di Google Drive atau kirim
//   ke diri sendiri supaya data aman kalau HP hilang atau ganti.
// - Excel: laporan yang bisa dibuka di Excel / Google Sheets.

import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/providers.dart';
import '../../iuran/domain/periode.dart';
import '../../laporan/domain/laporan.dart';

class CadanganRepository {
  CadanganRepository(this._db);
  final AppDatabase _db;

  static const penanda = 'kasin-backup';
  static const versiBackup = 1;

  static String _stempel(DateTime t) => DateFormat('yyyyMMdd-HHmm').format(t);
  static String namaFileBackup(DateTime t) => 'kasin-backup-${_stempel(t)}.json';
  static String namaFileExcel(DateTime t) => 'kasin-${_stempel(t)}.xlsx';

  /// Isi file backup (JSON) berisi semua data.
  Future<Uint8List> buatBackup(DateTime sekarang) async {
    final isi = {
      'aplikasi': penanda,
      'versi': versiBackup,
      'dibuat': sekarang.toIso8601String(),
      'pengaturan': [for (final p in await _db.select(_db.pengaturan).get()) p.toJson()],
      'anggota': [for (final a in await _db.select(_db.anggota).get()) a.toJson()],
      'transaksi': [for (final t in await _db.select(_db.transaksi).get()) t.toJson()],
      'undian': [for (final u in await _db.select(_db.undian).get()) u.toJson()],
    };
    return Uint8List.fromList(utf8.encode(const JsonEncoder.withIndent(' ').convert(isi)));
  }

  /// Memulihkan dari isi file backup. Data sekarang akan DIGANTI.
  /// Melempar [FormatException] kalau file bukan backup KASIN.
  Future<void> pulihkan(Uint8List isi) async {
    late final List<PengaturanData> pengaturan;
    late final List<AnggotaData> anggota;
    late final List<TransaksiData> transaksi;
    late final List<UndianData> undian;
    try {
      final data = jsonDecode(utf8.decode(isi)) as Map<String, dynamic>;
      if (data['aplikasi'] != penanda) throw const FormatException();
      List<Map<String, dynamic>> daftar(String k) => [for (final x in (data[k] as List? ?? const [])) x as Map<String, dynamic>];
      pengaturan = [for (final x in daftar('pengaturan')) PengaturanData.fromJson(x)];
      anggota = [for (final x in daftar('anggota')) AnggotaData.fromJson(x)];
      transaksi = [for (final x in daftar('transaksi')) TransaksiData.fromJson(x)];
      undian = [for (final x in daftar('undian')) UndianData.fromJson(x)];
    } catch (_) {
      throw const FormatException('File ini bukan backup KASIN');
    }
    await _db.transaction(() async {
      await _db.hapusSemua();
      await _db.batch((b) {
        b.insertAll(_db.anggota, anggota);
        b.insertAll(_db.transaksi, transaksi);
        b.insertAll(_db.undian, undian);
        b.insertAll(_db.pengaturan, pengaturan);
      });
    });
  }

  /// File Excel: lembar Transaksi, Iuran (per anggota per periode), dan Ringkasan.
  Future<Uint8List> eksporExcel({required JenisPeriode jenis, required int saldoAwal, required String namaGrup}) async {
    final anggota = await _db.select(_db.anggota).get();
    final transaksi = await _db.select(_db.transaksi).get()
      ..sort((a, b) => a.tanggal.compareTo(b.tanggal) != 0 ? a.tanggal.compareTo(b.tanggal) : a.id.compareTo(b.id));
    final nama = {for (final a in anggota) a.id: a.nama};
    final excel = Excel.createExcel();
    final bawaan = excel.getDefaultSheet() ?? 'Sheet1';
    final tebal = CellStyle(bold: true);

    void judul(Sheet s, List<String> kolom) {
      s.appendRow([for (final k in kolom) TextCellValue(k)]);
      for (var i = 0; i < kolom.length; i++) {
        s.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: s.maxRows - 1)).cellStyle = tebal;
      }
    }

    // Lembar transaksi
    final st = excel['Transaksi'];
    judul(st, ['Tanggal', 'Jenis', 'Keterangan', 'Anggota', 'Periode iuran', 'Masuk', 'Keluar']);
    for (final t in transaksi) {
      final masuk = t.jenis == JenisTransaksi.pemasukan;
      st.appendRow([
        TextCellValue(DateFormat('yyyy-MM-dd').format(t.tanggal)),
        TextCellValue(masuk ? 'Pemasukan' : 'Pengeluaran'),
        TextCellValue(t.catatan),
        TextCellValue(t.anggotaId == null ? '' : (nama[t.anggotaId] ?? '')),
        TextCellValue(t.periode == null ? '' : labelPeriode(t.periode!, jenis)),
        masuk ? IntCellValue(t.nominal) : null,
        masuk ? null : IntCellValue(t.nominal),
      ]);
    }

    // Lembar iuran: semua periode dari yang paling awal sampai sekarang.
    final si = excel['Iuran'];
    final kunciSemua = {for (final t in transaksi) if (t.periode != null) t.periode!}.toList()..sort();
    judul(si, ['Anggota', for (final k in kunciSemua) labelPeriode(k, jenis), 'Total lunas']);
    final bayar = {for (final t in transaksi) if (t.anggotaId != null && t.periode != null) '${t.anggotaId}|${t.periode}'};
    for (final a in anggota) {
      si.appendRow([
        TextCellValue(a.nama),
        for (final k in kunciSemua)
          if (a.sejak.compareTo(k) > 0)
            TextCellValue('·')
          else if (bayar.contains('${a.id}|$k'))
            TextCellValue('Lunas')
          else
            TextCellValue('Belum'),
        IntCellValue(kunciSemua.where((k) => bayar.contains('${a.id}|$k')).length),
      ]);
    }

    // Lembar ringkasan per bulan
    final sr = excel['Ringkasan'];
    sr.appendRow([TextCellValue('Grup'), TextCellValue(namaGrup)]);
    sr.appendRow([TextCellValue('Saldo awal'), IntCellValue(saldoAwal)]);
    sr.appendRow([]);
    judul(sr, ['Bulan', 'Masuk', 'Keluar', 'Saldo akhir']);
    final bulanSemua = {for (final t in transaksi) DateTime(t.tanggal.year, t.tanggal.month)}.toList()..sort();
    for (final b in bulanSemua) {
      final l = buatLaporan(bulan: b, jenis: jenis, anggota: anggota, semua: transaksi, saldoAwal: saldoAwal);
      sr.appendRow([TextCellValue(namaBulan(b)), IntCellValue(l.masuk), IntCellValue(l.keluar), IntCellValue(l.saldoAkhir)]);
    }

    excel.setDefaultSheet('Ringkasan');
    excel.delete(bawaan);
    return Uint8List.fromList(excel.encode()!);
  }
}

final cadanganRepositoryProvider = Provider((ref) => CadanganRepository(ref.watch(databaseProvider)));
