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

  test('nomor WA dirapikan ke format 62', () {
    expect(rapikanNomorWa('0812-3456-7890'), '6281234567890');
    expect(rapikanNomorWa('+62 812 3456 7890'), '6281234567890');
    expect(rapikanNomorWa('81234567890'), '6281234567890');
    expect(rapikanNomorWa('123'), isNull);
    expect(rapikanNomorWa(null), isNull);
  });

  test('tautan WA langsung ke nomor kalau ada', () {
    expect(tautanWhatsApp('Halo', nomor: '081234567890').toString(), 'https://wa.me/6281234567890?text=Halo');
    expect(tautanWhatsApp('Halo').toString(), 'https://wa.me/?text=Halo');
    expect(tautanWhatsApp('Halo', nomor: 'abc').toString(), 'https://wa.me/?text=Halo');
  });

  test('link grup WA', () {
    expect(linkGrupWaValid('https://chat.whatsapp.com/AbCdEf123456789'), isTrue);
    expect(linkGrupWaValid('https://wa.me/628123'), isFalse);
    expect(linkGrupWaValid('chat.whatsapp.com/AbCdEf123456789'), isFalse);
  });
}
