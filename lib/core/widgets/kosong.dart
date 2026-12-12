import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'kartu_tebal.dart';

/// Tampilan saat daftar masih kosong.
class Kosong extends StatelessWidget {
  const Kosong({super.key, required this.pesan, this.ikon = Icons.inbox_outlined});

  final String pesan;
  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    return KartuTebal(
      bayangan: false,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        children: [
          Icon(ikon, size: 32, color: context.gaya.redup),
          const SizedBox(height: 8),
          Text(pesan, textAlign: TextAlign.center, style: TextStyle(color: context.gaya.redup)),
        ],
      ),
    );
  }
}
