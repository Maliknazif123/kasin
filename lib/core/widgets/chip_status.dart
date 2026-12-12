import 'package:material_ui/material_ui.dart';

/// Label kecil membulat, misalnya "LUNAS" atau "KAS AMAN".
class ChipStatus extends StatelessWidget {
  const ChipStatus(this.teks, {super.key, required this.latar, required this.warnaTeks});

  final String teks;
  final Color latar;
  final Color warnaTeks;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(99)),
      child: Text(teks, style: TextStyle(color: warnaTeks, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
