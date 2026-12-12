// Format angka menjadi Rupiah, misalnya 1250000 -> "Rp1.250.000".

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

final _formatRupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);
final _formatAngka = NumberFormat.decimalPattern('id_ID');

/// 1250000 -> "Rp1.250.000", -5000 -> "-Rp5.000"
String rupiah(int nominal) => _formatRupiah.format(nominal);

/// 1250000 -> "1.250.000" (tanpa "Rp")
String angka(int nominal) => _formatAngka.format(nominal);

/// "1.250.000" -> 1250000. Mengembalikan null kalau kosong.
int? bacaNominal(String teks) {
  final hanyaAngka = teks.replaceAll(RegExp(r'[^0-9]'), '');
  if (hanyaAngka.isEmpty) return null;
  return int.tryParse(hanyaAngka);
}

/// Saat mengetik nominal, otomatis menambahkan titik ribuan:
/// ketik 1250000 -> tampil 1.250.000
class PemisahRibuanFormatter extends TextInputFormatter {
  /// Batas 999.999.999.999 supaya tidak salah ketik angka raksasa.
  static const maksDigit = 12;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digit = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    digit = digit.replaceFirst(RegExp(r'^0+'), '');
    if (digit.length > maksDigit) return oldValue;
    if (digit.isEmpty) return const TextEditingValue();
    final teks = angka(int.parse(digit));
    return TextEditingValue(text: teks, selection: TextSelection.collapsed(offset: teks.length));
  }
}
