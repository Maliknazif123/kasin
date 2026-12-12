import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/tanggal.dart';
import '../../../core/widgets/kosong.dart';
import '../../anggota/data/anggota_repository.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../data/transaksi_repository.dart';
import 'baris_transaksi.dart';

/// Semua transaksi, dikelompokkan per bulan.
class RiwayatPage extends ConsumerWidget {
  const RiwayatPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semua = ref.watch(transaksiProvider).value ?? const [];
    final anggota = ref.watch(anggotaProvider).value ?? const [];
    final grup = ref.watch(grupProvider).value;
    final isi = <Widget>[];
    String? bulanTerakhir;
    for (final t in semua) {
      final b = namaBulan(t.tanggal);
      if (b != bulanTerakhir) {
        isi.add(
          Padding(
            padding: EdgeInsets.only(top: isi.isEmpty ? 0 : 16, bottom: 8),
            child: Text(b, style: Theme.of(context).textTheme.titleLarge),
          ),
        );
        bulanTerakhir = b;
      }
      isi.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: BarisTransaksi(transaksi: t, anggota: anggota, jenisPeriode: grup!.periode),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Semua transaksi')),
      body: semua.isEmpty || grup == null
          ? const Padding(padding: EdgeInsets.all(16), child: Kosong(pesan: 'Belum ada transaksi.'))
          : ListView(padding: EdgeInsets.fromLTRB(16, 8, 16, 32 + MediaQuery.paddingOf(context).bottom), children: isi),
    );
  }
}
