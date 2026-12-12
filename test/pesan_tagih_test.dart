import 'package:flutter_test/flutter_test.dart';
import 'package:kasin/features/tagih/domain/pesan_tagih.dart';

void main() {
  test('pesan grup berisi daftar yang belum bayar', () {
    final p = pesanGrup(belum: ['Salsa', 'Dimas'], grup: 'Kas XII', iuran: 20000, periode: 'minggu ini');
    expect(p, startsWith('Reminder kas Kas XII minggu ini (Rp20.000/orang)'));
    expect(p, contains('Yang belum: Salsa, Dimas'));
  });

  test('pesan satu orang menyebut nama dan nominal', () {
    final p = pesanSatuOrang(nama: 'Salsa', grup: 'Kas XII', iuran: 20000, periode: 'minggu ini');
    expect(p, startsWith('Halo Salsa! Kas Kas XII minggu ini Rp20.000 ya.'));
  });

  test('tautan WhatsApp meng-encode pesan', () {
    final u = tautanWhatsApp('Halo & makasih');
    expect(u.host, 'wa.me');
    expect(u.queryParameters['text'], 'Halo & makasih');
  });
}
