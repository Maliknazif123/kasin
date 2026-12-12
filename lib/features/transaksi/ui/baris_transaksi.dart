import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/avatar_anggota.dart';
import '../../iuran/domain/periode.dart';
import '../data/transaksi_repository.dart';

/// Satu baris transaksi dengan tombol hapus (bisa dibatalkan).
class BarisTransaksi extends ConsumerWidget {
  const BarisTransaksi({super.key, required this.transaksi, required this.anggota, required this.jenisPeriode});

  final TransaksiData transaksi;
  final List<AnggotaData> anggota;
  final JenisPeriode jenisPeriode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = transaksi;
    final masuk = t.jenis == JenisTransaksi.pemasukan;
    final orang = anggota.where((a) => a.id == t.anggotaId).firstOrNull;
    final judul = t.catatan.isNotEmpty ? t.catatan : (masuk ? 'Pemasukan' : 'Pengeluaran');
    final keterangan = [
      tanggalPendek(t.tanggal),
      if (t.periode != null) 'iuran ${labelPeriode(t.periode!, jenisPeriode)}',
    ].join(' · ');

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: context.gaya.kartu,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.gaya.garis, width: 2),
      ),
      child: Row(
        children: [
          if (orang != null)
            AvatarAnggota(nama: orang.nama, warna: Color(orang.warna), avatar: orang.avatar, ukuran: 36)
          else
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: masuk ? const Color(0xFFB8F5D0) : warnaKuning,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: warnaHitam, width: 2),
              ),
              child: Icon(masuk ? Icons.arrow_downward : Icons.arrow_upward, size: 18, color: warnaHitam),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul, style: const TextStyle(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(keterangan, style: TextStyle(fontSize: 12, color: context.gaya.redup)),
              ],
            ),
          ),
          Text(
            '${masuk ? '+' : '−'}${angka(t.nominal)}',
            style: TextStyle(fontWeight: FontWeight.w700, color: masuk ? context.warnaMasuk : context.warnaKeluar),
          ),
          IconButton(
            tooltip: 'Hapus transaksi',
            icon: const Icon(Icons.close, size: 18),
            onPressed: () async {
              final repo = ref.read(transaksiRepositoryProvider);
              final pesan = ScaffoldMessenger.of(context);
              await repo.hapus(t.id);
              pesan
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: const Text('Transaksi dihapus'),
                    action: SnackBarAction(label: 'Batal', onPressed: () => repo.pulihkan(t)),
                  ),
                );
            },
          ),
        ],
      ),
    );
  }
}
