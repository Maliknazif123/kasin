import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Kotak kecil berisi huruf depan nama anggota.
class AvatarAnggota extends StatelessWidget {
  const AvatarAnggota({super.key, required this.nama, required this.warna, this.ukuran = 38});

  final String nama;
  final Color warna;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(ukuran * 0.32),
        border: Border.all(color: warnaHitam, width: 2),
      ),
      child: Text(
        nama.isEmpty ? '?' : nama.characters.first.toUpperCase(),
        style: TextStyle(fontWeight: FontWeight.w700, color: warnaHitam, fontSize: ukuran * 0.38),
      ),
    );
  }
}
