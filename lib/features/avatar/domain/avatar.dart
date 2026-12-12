// Avatar rakitan ala Gen Z: pilih kulit, rambut, ekspresi, lalu tambah aksesori.
//
// Avatar disimpan sebagai kode pendek, misalnya "v1:1.2.0.3.1.0.1.1.3.0",
// lalu digambar menjadi SVG. SVG yang sama dipakai di aplikasi (flutter_svg)
// dan di halaman laporan web, jadi tampilannya selalu sama.

import 'dart:math';

class PilihanAvatar {
  const PilihanAvatar(this.judul, this.label);
  final String judul;
  final List<String> label;
  int get jumlah => label.length;
}

/// Urutan bagian sama dengan urutan angka di kode avatar.
const bagianAvatar = [
  PilihanAvatar('Kulit', ['Terang', 'Kuning langsat', 'Sawo matang', 'Cokelat', 'Gelap']),
  PilihanAvatar('Rambut', ['Botak', 'Pendek', 'Panjang', 'Keriting', 'Cepol', 'Mohawk', 'Hijab', 'Belah tengah']),
  PilihanAvatar('Warna rambut', ['Hitam', 'Cokelat', 'Karamel', 'Pirang', 'Oranye', 'Lilac', 'Biru', 'Pink']),
  PilihanAvatar('Latar', ['Pink', 'Langit', 'Kuning', 'Lime', 'Peach', 'Lilac', 'Mint']),
  PilihanAvatar('Baju', ['Hitam', 'Oranye', 'Lilac', 'Lime', 'Biru', 'Putih', 'Pink']),
  PilihanAvatar('Mata', ['Biasa', 'Senyum', 'Kedip', 'Bintang', 'Love']),
  PilihanAvatar('Mulut', ['Senyum', 'Ketawa', 'Datar', 'Melet', 'Kaget']),
  PilihanAvatar('Kacamata', ['Tidak', 'Bulat', 'Hitam', 'Kotak']),
  PilihanAvatar('Kepala', ['Tidak', 'Headphone', 'Topi', 'Kupluk', 'Mahkota', 'Bando']),
  PilihanAvatar('Bawaan', ['Tidak', 'Kamera', 'Kalung bintang', 'Gitar mini']),
];

const _kulit = ['#FFE0C7', '#F6C9A0', '#D9A06F', '#A86B3C', '#6B4226'];
const _rambut = ['#111111', '#5A3A22', '#C98B3B', '#F2D16B', '#FF8A3D', '#C9B8FF', '#7FD6FF', '#FF7FB6'];
const _latar = ['#FFD6E8', '#BFE9FF', '#FFE07A', '#C6F432', '#FFB98A', '#E3D8FF', '#B8F5D0'];
const _baju = ['#111111', '#FF8A3D', '#C9B8FF', '#C6F432', '#7FD6FF', '#FFFFFF', '#FF7FB6'];
const _h = '#111111';

class Avatar {
  Avatar(List<int> nilai)
    : nilai = List.unmodifiable([
        for (var i = 0; i < bagianAvatar.length; i++)
          (i < nilai.length ? nilai[i] : 0).clamp(0, bagianAvatar[i].jumlah - 1),
      ]);

  final List<int> nilai;

  int get kulit => nilai[0];
  int get rambut => nilai[1];
  int get warnaRambut => nilai[2];
  int get latar => nilai[3];
  int get baju => nilai[4];
  int get mata => nilai[5];
  int get mulut => nilai[6];
  int get kacamata => nilai[7];
  int get kepala => nilai[8];
  int get bawaan => nilai[9];

  Avatar ganti(int bagian, int pilihan) => Avatar([...nilai]..[bagian] = pilihan);

  String get kode => 'v1:${nilai.join('.')}';

  /// Baca kode avatar. Kode rusak atau kosong menghasilkan null.
  static Avatar? dariKode(String? kode) {
    if (kode == null || !kode.startsWith('v1:')) return null;
    final angka = kode.substring(3).split('.').map(int.tryParse).toList();
    if (angka.isEmpty || angka.any((a) => a == null)) return null;
    return Avatar(angka.cast<int>());
  }

  /// Avatar acak, dipakai sebagai titik awal supaya tidak semua orang sama.
  static Avatar acak([Random? r]) {
    final a = r ?? Random();
    return Avatar([
      for (var i = 0; i < bagianAvatar.length; i++)
        // Aksesori lebih sering kosong supaya tidak terlalu ramai.
        i >= 7 && a.nextInt(3) > 0 ? 0 : a.nextInt(bagianAvatar[i].jumlah),
    ]);
  }

  @override
  bool operator ==(Object other) => other is Avatar && other.kode == kode;

  @override
  int get hashCode => kode.hashCode;
}

/// Gambar avatar sebagai SVG 100x100.
String avatarSvg(Avatar a) {
  final kulit = _kulit[a.kulit];
  final rambut = _rambut[a.warnaRambut];
  final b = StringBuffer()
    ..write('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">')
    ..write('<rect x="2" y="2" width="96" height="96" rx="30" fill="${_latar[a.latar]}" stroke="$_h" stroke-width="4"/>')
    ..write('<clipPath id="c"><rect x="4" y="4" width="92" height="92" rx="28"/></clipPath><g clip-path="url(#c)">');

  // Rambut bagian belakang (panjang) dan hijab digambar sebelum badan & kepala.
  if (a.rambut == 2) {
    b.write('<path d="M24 46 Q24 20 50 20 Q76 20 76 46 L80 84 L20 84 Z" fill="$rambut" stroke="$_h" stroke-width="3"/>');
  }
  if (a.rambut == 6) {
    b.write('<path d="M20 100 L20 50 Q20 14 50 14 Q80 14 80 50 L80 100 Z" fill="$rambut" stroke="$_h" stroke-width="3"/>');
  }

  // Badan.
  b.write('<path d="M14 104 Q14 74 50 74 Q86 74 86 104 Z" fill="${_baju[a.baju]}" stroke="$_h" stroke-width="3"/>');
  // Leher & kepala.
  b.write('<rect x="43" y="62" width="14" height="14" fill="$kulit" stroke="$_h" stroke-width="3"/>');
  final rKepala = a.rambut == 6 ? 19 : 22;
  b.write('<circle cx="50" cy="46" r="$rKepala" fill="$kulit" stroke="$_h" stroke-width="3"/>');
  // Pipi merona.
  b.write('<circle cx="37" cy="53" r="3.5" fill="#FF7FB6" opacity=".45"/><circle cx="63" cy="53" r="3.5" fill="#FF7FB6" opacity=".45"/>');

  // Rambut bagian atas.
  switch (a.rambut) {
    case 1:
      b.write('<path d="M28 44 Q28 22 50 22 Q72 22 72 44 Q62 34 50 36 Q38 34 28 44 Z" fill="$rambut" stroke="$_h" stroke-width="3"/>');
    case 2:
      b.write('<path d="M28 46 Q28 22 50 22 Q72 22 72 46 Q64 30 50 32 Q36 30 28 46 Z" fill="$rambut" stroke="$_h" stroke-width="3"/>');
    case 3:
      for (final (x, y) in [(32, 34), (40, 26), (50, 23), (60, 26), (68, 34), (29, 43), (71, 43)]) {
        b.write('<circle cx="$x" cy="$y" r="8" fill="$rambut" stroke="$_h" stroke-width="3"/>');
      }
    case 4:
      b.write('<circle cx="50" cy="18" r="9" fill="$rambut" stroke="$_h" stroke-width="3"/>');
      b.write('<path d="M28 44 Q28 24 50 24 Q72 24 72 44 Q60 32 50 33 Q40 32 28 44 Z" fill="$rambut" stroke="$_h" stroke-width="3"/>');
    case 5:
      b.write('<path d="M42 30 L44 12 L48 24 L50 8 L52 24 L56 12 L58 30 Z" fill="$rambut" stroke="$_h" stroke-width="3" stroke-linejoin="round"/>');
    case 6:
      b.write('<path d="M31 42 Q32 26 50 26 Q68 26 69 42 Q60 33 50 33 Q40 33 31 42 Z" fill="$rambut" stroke="$_h" stroke-width="3"/>');
    case 7:
      b.write('<path d="M28 48 Q26 22 50 22 Q74 22 72 48 Q70 34 52 32 L50 38 L48 32 Q30 34 28 48 Z" fill="$rambut" stroke="$_h" stroke-width="3"/>');
  }

  // Mata.
  const kiri = 42, kanan = 58, y = 46;
  void titik(int x) => b.write('<circle cx="$x" cy="$y" r="3" fill="$_h"/>');
  void lengkung(int x) =>
      b.write('<path d="M${x - 4} ${y + 1} Q$x ${y - 4} ${x + 4} ${y + 1}" fill="none" stroke="$_h" stroke-width="2.6" stroke-linecap="round"/>');
  switch (a.mata) {
    case 0:
      titik(kiri);
      titik(kanan);
    case 1:
      lengkung(kiri);
      lengkung(kanan);
    case 2:
      titik(kiri);
      lengkung(kanan);
    case 3:
      for (final x in [kiri, kanan]) {
        b.write('<path d="M$x ${y - 5} L${x + 1.5} ${y - 1.5} L${x + 5} $y L${x + 1.5} ${y + 1.5} L$x ${y + 5} '
            'L${x - 1.5} ${y + 1.5} L${x - 5} $y L${x - 1.5} ${y - 1.5} Z" fill="#FFE07A" stroke="$_h" stroke-width="1.5"/>');
      }
    case 4:
      for (final x in [kiri, kanan]) {
        b.write('<path d="M$x ${y + 4} L${x - 4.5} ${y - 0.5} Q${x - 4.5} ${y - 4.5} $x ${y - 2} '
            'Q${x + 4.5} ${y - 4.5} ${x + 4.5} ${y - 0.5} Z" fill="#FF3D7F" stroke="$_h" stroke-width="1.2"/>');
      }
  }

  // Mulut.
  switch (a.mulut) {
    case 0:
      b.write('<path d="M43 56 Q50 62 57 56" fill="none" stroke="$_h" stroke-width="2.6" stroke-linecap="round"/>');
    case 1:
      b.write('<path d="M42 55 L58 55 Q57 65 50 65 Q43 65 42 55 Z" fill="#fff" stroke="$_h" stroke-width="2.4" stroke-linejoin="round"/>');
    case 2:
      b.write('<path d="M44 58 L56 58" stroke="$_h" stroke-width="2.6" stroke-linecap="round"/>');
    case 3:
      b.write('<path d="M43 56 Q50 61 57 56" fill="none" stroke="$_h" stroke-width="2.6" stroke-linecap="round"/>');
      b.write('<path d="M48 58.5 L48 63 Q50 66 52 63 L52 58.5" fill="#FF7FB6" stroke="$_h" stroke-width="1.8"/>');
    case 4:
      b.write('<ellipse cx="50" cy="59" rx="3.5" ry="4.5" fill="$_h"/>');
  }

  // Kacamata.
  switch (a.kacamata) {
    case 1:
      b.write('<circle cx="$kiri" cy="$y" r="7" fill="none" stroke="$_h" stroke-width="2.5"/>'
          '<circle cx="$kanan" cy="$y" r="7" fill="none" stroke="$_h" stroke-width="2.5"/>'
          '<path d="M49 46 L51 46" stroke="$_h" stroke-width="2.5"/>');
    case 2:
      b.write('<path d="M33 41 L49 41 L48 49 Q41 53 35 49 Z M51 41 L67 41 L65 49 Q59 53 52 49 Z" fill="$_h"/>'
          '<path d="M30 41 L70 41" stroke="$_h" stroke-width="2.5"/>'
          '<path d="M37 43 L41 43" stroke="#fff" stroke-width="1.5" stroke-linecap="round"/>');
    case 3:
      b.write('<rect x="34" y="40" width="15" height="11" rx="2" fill="#BFE9FF" fill-opacity=".35" stroke="$_h" stroke-width="2.5"/>'
          '<rect x="51" y="40" width="15" height="11" rx="2" fill="#BFE9FF" fill-opacity=".35" stroke="$_h" stroke-width="2.5"/>');
  }

  // Aksesori kepala.
  switch (a.kepala) {
    case 1:
      b.write('<path d="M25 48 Q25 18 50 18 Q75 18 75 48" fill="none" stroke="$_h" stroke-width="5"/>'
          '<rect x="19" y="42" width="11" height="16" rx="5" fill="#FF8A3D" stroke="$_h" stroke-width="3"/>'
          '<rect x="70" y="42" width="11" height="16" rx="5" fill="#FF8A3D" stroke="$_h" stroke-width="3"/>');
    case 2:
      b.write('<path d="M27 36 Q28 16 50 16 Q72 16 73 36 Z" fill="#FF8A3D" stroke="$_h" stroke-width="3"/>'
          '<path d="M50 34 L86 34 Q86 40 76 40 L50 40 Z" fill="#FF8A3D" stroke="$_h" stroke-width="3" stroke-linejoin="round"/>'
          '<circle cx="50" cy="16" r="2.5" fill="$_h"/>');
    case 3:
      b.write('<path d="M26 38 Q26 12 50 12 Q74 12 74 38 Z" fill="#C9B8FF" stroke="$_h" stroke-width="3"/>'
          '<rect x="24" y="33" width="52" height="9" rx="4" fill="#C9B8FF" stroke="$_h" stroke-width="3"/>'
          '<circle cx="50" cy="10" r="5" fill="#fff" stroke="$_h" stroke-width="3"/>');
    case 4:
      b.write('<path d="M34 30 L34 14 L42 22 L50 10 L58 22 L66 14 L66 30 Z" fill="#FFE07A" stroke="$_h" stroke-width="3" stroke-linejoin="round"/>'
          '<circle cx="50" cy="24" r="2.5" fill="#FF3D7F"/>');
    case 5:
      b.write('<path d="M28 38 Q30 22 50 22 Q70 22 72 38" fill="none" stroke="#FF3D7F" stroke-width="5" stroke-linecap="round"/>'
          '<circle cx="66" cy="27" r="5" fill="#FF3D7F" stroke="$_h" stroke-width="2"/>');
  }

  // Bawaan di dada.
  switch (a.bawaan) {
    case 1:
      b.write('<path d="M38 74 L44 86 M62 74 L56 86" stroke="$_h" stroke-width="2"/>'
          '<rect x="38" y="82" width="24" height="16" rx="3" fill="#333" stroke="$_h" stroke-width="2.5"/>'
          '<circle cx="50" cy="90" r="5" fill="#BFE9FF" stroke="#fff" stroke-width="2"/>'
          '<rect x="41" y="80" width="6" height="3" fill="#333"/>');
    case 2:
      b.write('<path d="M40 74 Q50 86 60 74" fill="none" stroke="#FFE07A" stroke-width="2.5"/>'
          '<path d="M50 80 L52 85 L57 85 L53 88 L55 93 L50 90 L45 93 L47 88 L43 85 L48 85 Z" fill="#FFE07A" stroke="$_h" stroke-width="1.8"/>');
    case 3:
      b.write('<path d="M58 78 L80 70" stroke="$_h" stroke-width="3"/>'
          '<ellipse cx="54" cy="88" rx="9" ry="7" fill="#FF8A3D" stroke="$_h" stroke-width="2.5"/>'
          '<circle cx="54" cy="88" r="2.5" fill="$_h"/>');
  }

  b.write('</g></svg>');
  return b.toString();
}
