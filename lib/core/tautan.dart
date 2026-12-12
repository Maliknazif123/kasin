// Membuka aplikasi dari link undangan (kasin://gabung?k=KODE).
//
// Halaman web laporan punya tombol "Buka di aplikasi" yang memakai tautan ini.
// MainActivity menyimpan tautan yang membuka aplikasi, lalu kita ambil lewat
// MethodChannel saat aplikasi mulai atau kembali dari latar belakang.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/gabung/data/gabung_repository.dart';
import '../features/gabung/ui/gabung_page.dart';
import '../features/grup_online/domain/ringkasan_online.dart';
import '../features/pengaturan/data/pengaturan_repository.dart';

const _saluran = MethodChannel('id.kasin.app/tautan');

class Penaut extends ConsumerStatefulWidget {
  const Penaut({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<Penaut> createState() => _PenautState();
}

class _PenautState extends ConsumerState<Penaut> {
  late final AppLifecycleListener _siklus;

  @override
  void initState() {
    super.initState();
    _siklus = AppLifecycleListener(onResume: _cek);
    WidgetsBinding.instance.addPostFrameCallback((_) => _cek());
  }

  @override
  void dispose() {
    _siklus.dispose();
    super.dispose();
  }

  Future<void> _cek() async {
    String? tautan;
    try {
      tautan = await _saluran.invokeMethod<String>('ambil');
    } on MissingPluginException {
      return; // tes atau platform tanpa saluran ini
    } on PlatformException {
      return;
    }
    final kode = tautan == null ? null : bacaKodeGrup(tautan);
    if (kode == null || !mounted) return;
    final bendahara = ref.read(grupProvider).value != null;
    final kodeSaya = await ref.read(gabungRepositoryProvider).kode();
    if (!mounted) return;
    if (bendahara || kodeSaya != null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            bendahara ? 'HP ini sudah jadi bendahara grup lain.' : 'Kamu sudah tergabung di grup. Keluar dulu dari menu Saya.',
          ),
        ),
      );
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => GabungPage(kodeAwal: kode)));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
