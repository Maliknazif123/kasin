import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/pengaturan/data/pengaturan_repository.dart';
import '../theme/app_theme.dart';

/// Tombol cepat di pojok kanan atas untuk ganti mode terang / gelap.
class TombolTema extends ConsumerWidget {
  const TombolTema({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gelap = context.gelap;
    return IconButton(
      tooltip: gelap ? 'Ganti ke mode terang' : 'Ganti ke mode gelap',
      style: IconButton.styleFrom(
        fixedSize: const Size(44, 44),
        backgroundColor: context.gaya.kartu,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: context.gaya.garis, width: 2),
        ),
      ),
      icon: Icon(gelap ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
      onPressed: () => ref
          .read(pengaturanRepositoryProvider)
          .simpan(PengaturanRepository.kunciTema, (gelap ? ThemeMode.light : ThemeMode.dark).name),
    );
  }
}
