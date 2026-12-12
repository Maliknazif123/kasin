// Pesan tagihan yang santai supaya bendahara tidak sungkan nagih.

import '../../../core/format/rupiah.dart';

const _penutup = [
  'Bendahara udah nunggu kayak nunggu chat doi, hehe.',
  'Biar kas aman dan bendahara tetap waras.',
  'Dikit lagi lunas semua, jangan jadi yang terakhir ya.',
];

/// Pesan untuk satu orang, misalnya lewat chat pribadi.
String pesanSatuOrang({required String nama, required String grup, required int iuran, required String periode}) =>
    'Halo $nama! Kas $grup $periode ${rupiah(iuran)} ya. ${_penutup[nama.length % _penutup.length]} Makasih!';

/// Pesan untuk grup berisi daftar yang belum bayar.
String pesanGrup({required List<String> belum, required String grup, required int iuran, required String periode}) =>
    'Reminder kas $grup $periode (${rupiah(iuran)}/orang)\n'
    'Yang belum: ${belum.join(', ')}\n'
    '${_penutup[belum.length % _penutup.length]}';

/// Rapikan nomor HP Indonesia ke format internasional tanpa '+', misalnya
/// '0812-3456-789' jadi '628123456789'. Null kalau nomornya tidak masuk akal.
String? rapikanNomorWa(String? nomor) {
  if (nomor == null) return null;
  var d = nomor.replaceAll(RegExp(r'[^0-9]'), '');
  if (d.startsWith('0')) {
    d = '62${d.substring(1)}';
  } else if (d.startsWith('8')) {
    d = '62$d';
  }
  return d.length >= 10 && d.length <= 15 ? d : null;
}

/// Tautan WhatsApp dengan pesan sudah terisi. Dengan [nomor], langsung membuka
/// chat orang itu; tanpa nomor, WhatsApp menampilkan pilihan chat.
Uri tautanWhatsApp(String pesan, {String? nomor}) {
  final n = rapikanNomorWa(nomor);
  return Uri.https('wa.me', n == null ? '/' : '/$n', {'text': pesan});
}

/// Link undangan grup WhatsApp yang valid (chat.whatsapp.com/...).
bool linkGrupWaValid(String link) =>
    RegExp(r'^https://chat\.whatsapp\.com/[A-Za-z0-9]{10,}').hasMatch(link.trim());
