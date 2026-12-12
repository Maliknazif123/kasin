import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/avatar/domain/avatar.dart';
import '../theme/app_theme.dart';

/// Avatar anggota: gambar rakitan kalau ada, kalau belum pakai huruf depan nama.
class AvatarAnggota extends StatelessWidget {
  const AvatarAnggota({super.key, required this.nama, required this.warna, this.avatar, this.ukuran = 38});

  final String nama;
  final Color warna;

  /// Kode avatar rakitan (lihat avatar.dart).
  final String? avatar;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    final rakit = Avatar.dariKode(avatar);
    if (rakit != null) {
      return SizedBox(
        width: ukuran,
        height: ukuran,
        child: SvgPicture.string(avatarSvg(rakit), width: ukuran, height: ukuran),
      );
    }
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
