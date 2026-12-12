import 'package:flutter_test/flutter_test.dart';
import 'package:kasin/core/format/rupiah.dart';

void main() {
  test('format Rupiah', () {
    expect(rupiah(1250000), 'Rp1.250.000');
    expect(angka(20000), '20.000');
  });

  test('baca nominal', () {
    expect(bacaNominal('1.250.000'), 1250000);
    expect(bacaNominal(''), isNull);
  });

  test('pemisah ribuan saat mengetik', () {
    final f = PemisahRibuanFormatter();
    final hasil = f.formatEditUpdate(TextEditingValue.empty, const TextEditingValue(text: '20000'));
    expect(hasil.text, '20.000');
  });
}
