// Definisi tabel database.
//
// Drift membaca kelas-kelas di bawah ini lalu otomatis membuat kode
// (file app_database.g.dart) untuk menyimpan dan membaca data.
// Setiap kelas = satu tabel, setiap getter = satu kolom.

import 'package:drift/drift.dart';

/// Jenis transaksi: uang masuk atau uang keluar dari kas.
enum JenisTransaksi { pemasukan, pengeluaran }

/// Anggota grup yang wajib bayar iuran.
class Anggota extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nama => text().withLength(min: 1, max: 40)();

  /// Warna avatar dalam format angka ARGB, misalnya 0xFFFFD6E8.
  IntColumn get warna => integer()();
  IntColumn get urutan => integer().withDefault(const Constant(0))();

  /// Periode pertama anggota ini wajib bayar (kunci periode, lihat periode.dart).
  /// Dipakai supaya anggota baru tidak memutus streak periode sebelumnya.
  TextColumn get sejak => text()();
  DateTimeColumn get dibuatPada => dateTime().withDefault(currentDateAndTime)();

  /// Kode avatar rakitan (lihat avatar.dart), null = pakai huruf depan nama.
  TextColumn get avatar => text().nullable()();

  /// Id akun anggota di Firebase kalau dia sudah gabung lewat aplikasi.
  TextColumn get akun => text().nullable()();

  /// Nomor WhatsApp anggota (opsional), supaya tagihan langsung ke chat dia.
  TextColumn get nomorWa => text().nullable()();

  /// Ikut arisan berapa nomor, dalam satuan setengah: 1 = setengah (patungan
  /// berdua), 2 = satu nomor (biasa), 4 = dobel. Iurannya ikut dikali.
  IntColumn get bagian => integer().withDefault(const Constant(2))();

  /// Periode pertama anggota ini TIDAK wajib bayar lagi karena sudah keluar
  /// dari grup (kunci periode). Null = masih aktif. Riwayatnya tetap disimpan.
  TextColumn get keluar => text().nullable()();
}

/// Satu catatan uang masuk atau keluar dari kas.
class Transaksi extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get jenis => intEnum<JenisTransaksi>()();

  /// Nominal dalam Rupiah (bilangan bulat, tanpa sen).
  IntColumn get nominal => integer()();
  TextColumn get catatan => text().withDefault(const Constant(''))();
  DateTimeColumn get tanggal => dateTime()();

  /// Diisi kalau transaksi ini iuran dari seorang anggota.
  /// Kalau anggota dihapus, iurannya tetap tercatat sebagai pemasukan biasa.
  IntColumn get anggotaId => integer().nullable().references(Anggota, #id, onDelete: KeyAction.setNull)();

  /// Periode iuran yang dibayar, misalnya "2026-12-07" (mingguan) atau "2026-12" (bulanan).
  TextColumn get periode => text().nullable()();
  DateTimeColumn get dibuatPada => dateTime().withDefault(currentDateAndTime)();
}

/// Hasil kocokan arisan: siapa yang menang di putaran berapa.
class Undian extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Kalau anggota dihapus, riwayat undiannya ikut terhapus.
  IntColumn get anggotaId => integer().references(Anggota, #id, onDelete: KeyAction.cascade)();

  /// Putaran ke berapa (1, 2, ...). Satu putaran selesai kalau semua anggota sudah menang.
  IntColumn get putaran => integer()();

  /// Uang yang diterima pemenang (iuran x jumlah peserta saat dikocok).
  IntColumn get nominal => integer()();
  DateTimeColumn get tanggal => dateTime()();
}

/// Pengaturan sederhana berbentuk kunci-nilai (nama grup, iuran, tema, dll).
class Pengaturan extends Table {
  TextColumn get kunci => text()();
  TextColumn get nilai => text()();

  @override
  Set<Column> get primaryKey => {kunci};
}
