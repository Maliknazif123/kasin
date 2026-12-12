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

/// Tautan WhatsApp yang membuka pilihan chat dengan pesan sudah terisi.
Uri tautanWhatsApp(String pesan) => Uri.https('wa.me', '/', {'text': pesan});
