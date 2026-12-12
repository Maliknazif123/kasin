import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kasin/features/iuran/domain/periode.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  const minggu = JenisPeriode.mingguan;
  const bulan = JenisPeriode.bulanan;

  test('kunci mingguan = hari Senin', () {
    expect(kunciPeriode(DateTime(2026, 12, 12), minggu), '2026-12-07'); // Sabtu
    expect(kunciPeriode(DateTime(2026, 12, 7), minggu), '2026-12-07'); // Senin
    expect(kunciPeriode(DateTime(2026, 12, 13), minggu), '2026-12-07'); // Minggu
    expect(kunciPeriode(DateTime(2027, 1, 1), minggu), '2026-12-28'); // lintas tahun
  });

  test('kunci bulanan', () {
    expect(kunciPeriode(DateTime(2026, 3, 31), bulan), '2026-03');
  });

  test('geser periode maju dan mundur', () {
    expect(geserPeriode('2026-12-28', minggu, 1), '2027-01-04');
    expect(geserPeriode('2026-01-05', minggu, -1), '2025-12-29');
    expect(geserPeriode('2026-01', bulan, -1), '2025-12');
    expect(geserPeriode('2026-12', bulan, 1), '2027-01');
  });

  test('label periode', () {
    expect(labelPeriode('2026-12-07', minggu), '7–13 Des');
    expect(labelPeriode('2026-11-30', minggu), '30 Nov–6 Des');
    expect(labelPeriode('2026-12', bulan), 'Desember 2026');
  });

  test('sebut periode sekarang', () {
    final kini = DateTime(2026, 12, 12);
    expect(sebutPeriode('2026-12-07', minggu, kini), 'minggu ini');
    expect(sebutPeriode('2026-12', bulan, kini), 'bulan ini');
    expect(sebutPeriode('2026-11-30', minggu, kini), '30 Nov–6 Des');
  });
}
