import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kasin/core/database/app_database.dart';
import 'package:kasin/features/rekap/domain/rekap.dart';

TransaksiData t(int id, JenisTransaksi j, int n, DateTime tgl, {int? anggota, String catatan = ''}) => TransaksiData(
  id: id,
  jenis: j,
  nominal: n,
  catatan: catatan,
  tanggal: tgl,
  anggotaId: anggota,
  dibuatPada: tgl,
);

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  const masuk = JenisTransaksi.pemasukan;
  const keluar = JenisTransaksi.pengeluaran;
  final anggota = [
    AnggotaData(id: 1, nama: 'Nadia', warna: 0, urutan: 0, sejak: '2026-11', dibuatPada: DateTime(2026), bagian: 2),
    AnggotaData(id: 2, nama: 'Raka', warna: 0, urutan: 1, sejak: '2026-11', dibuatPada: DateTime(2026), bagian: 2),
  ];
  final data = [
    t(1, masuk, 20000, DateTime(2026, 11, 3), anggota: 1),
    t(2, masuk, 20000, DateTime(2026, 12, 1), anggota: 1),
    t(3, masuk, 20000, DateTime(2026, 12, 8), anggota: 1),
    t(4, masuk, 20000, DateTime(2026, 12, 8), anggota: 2),
    t(5, keluar, 90000, DateTime(2026, 12, 5), catatan: 'Fotokopi modul'),
    t(6, keluar, 35000, DateTime(2026, 12, 9), catatan: 'Spidol'),
  ];

  test('rekap bulan Desember', () {
    final r = hitungRekap(DateTime(2026, 12), data, anggota);
    expect(r.masuk, 60000);
    expect(r.keluar, 125000);
    expect(r.jumlahPengeluaran, 2);
    expect(r.perubahanPersen, 200);
    expect(r.palingRajin?.nama, 'Nadia');
    expect(r.jumlahBayarPalingRajin, 2);
    expect(r.pengeluaranTerbesar?.catatan, 'Fotokopi modul');
    expect(judulRekap(r, 'Kas XII'), 'Kas XII lagi banyak belanja nih');
  });

  test('bulan kosong', () {
    final r = hitungRekap(DateTime(2026, 1), data, anggota);
    expect(r.kosong, isTrue);
    expect(r.perubahanPersen, isNull);
    expect(judulRekap(r, 'Kas XII'), 'Bulan ini masih sepi');
  });

  test('teks rekap untuk WhatsApp', () {
    final teks = teksRekap(hitungRekap(DateTime(2026, 12), data, anggota), 'Kas XII', 1000000);
    expect(teks, contains('Rekap kas Kas XII Desember 2026'));
    expect(teks, contains('Keluar: Rp125.000 (terbesar: Fotokopi modul)'));
    expect(teks, contains('Paling rajin: Nadia'));
  });
}
