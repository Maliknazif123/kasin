// Kartu khas Kaskuy: sudut membulat, garis tebal, bayangan kotak tanpa blur.

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class KartuTebal extends StatelessWidget {
  const KartuTebal({
    super.key,
    required this.child,
    this.warna,
    this.warnaBayangan,
    this.padding = const EdgeInsets.all(16),
    this.bayangan = true,
    this.onTap,
  });

  final Widget child;

  /// Warna latar. Kosong = warna kartu biasa (putih / abu gelap).
  final Color? warna;
  final Color? warnaBayangan;
  final EdgeInsetsGeometry padding;
  final bool bayangan;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final gaya = context.gaya;
    // Kartu berwarna cerah selalu bergaris hitam supaya teks hitamnya kontras.
    final garis = warna == null ? gaya.garis : warnaHitam;
    final radius = BorderRadius.circular(radiusKartu);
    Widget isi = Padding(padding: padding, child: child);
    if (onTap != null) {
      isi = InkWell(borderRadius: radius, onTap: onTap, child: isi);
    }
    return Container(
      decoration: BoxDecoration(
        color: warna ?? gaya.kartu,
        borderRadius: radius,
        border: Border.all(color: garis, width: 2),
        boxShadow: bayangan ? [BoxShadow(color: warnaBayangan ?? gaya.garis, offset: const Offset(4, 4))] : null,
      ),
      child: Material(type: MaterialType.transparency, child: isi),
    );
  }
}
