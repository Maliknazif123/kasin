// Halaman streak: kalender periode, mana yang lunas semua (api) dan mana yang bolong.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/kartu_tebal.dart';
import '../../anggota/data/anggota_repository.dart';
import '../../iuran/domain/periode.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../../transaksi/data/transaksi_repository.dart';
import '../domain/statistik.dart';

class StreakPage extends ConsumerWidget {
  const StreakPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grup = ref.watch(grupProvider).value;
    final semua = ref.watch(transaksiProvider).value ?? const [];
    final anggota = ref.watch(anggotaProvider).value ?? const [];
    final teks = Theme.of(context).textTheme;
    if (grup == null) return const Scaffold();
    final sekarang = ref.watch(jamProvider)();
    final jenis = grup.periode;
    final streak = hitungStreak(anggota, semua, jenis, sekarang);
    final kalender = kalenderStreak(anggota, semua, jenis, sekarang);
    final terpanjang = streakTerpanjang(kalender);
    final jumlahLunas = kalender.where((p) => p.status == StatusStreak.lunas).length;
    final berjalan = kalender.isNotEmpty && kalender.last.status == StatusStreak.berjalan ? kalender.last : null;

    // Kelompokkan per tahun (bulanan) atau per bulan (mingguan).
    final kelompok = <String, List<PeriodeStreak>>{};
    for (final p in kalender) {
      final a = awalPeriode(p.kunci);
      final judul = jenis == JenisPeriode.bulanan ? '${a.year}' : DateFormat('MMMM y', 'id_ID').format(a);
      kelompok.putIfAbsent(judul, () => []).add(p);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Streak kas')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          KartuTebal(
            warna: warnaHitam,
            warnaBayangan: warnaOranye,
            child: Row(
              children: [
                Icon(
                  streak > 0 ? Icons.local_fire_department : Icons.local_fire_department_outlined,
                  color: streak > 0 ? warnaOranye : const Color(0xFF777777),
                  size: 56,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$streak ${jenis.satuan} beruntun', style: teks.headlineSmall?.copyWith(color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(
                        berjalan != null
                            ? '${jenis.satuan[0].toUpperCase()}${jenis.satuan.substring(1)} ini baru ${berjalan.lunas}/${berjalan.wajib} lunas. Kejar biar apinya nambah!'
                            : streak > 0
                            ? 'Semua anggota lunas terus. Pertahankan!'
                            : 'Lunasin semua anggota buat nyalain api.',
                        style: const TextStyle(color: Color(0xFFCFCFCF), fontSize: 13, height: 1.35),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _Angka(nilai: '$terpanjang', label: 'Streak terpanjang', warna: warnaLime)),
              const SizedBox(width: 12),
              Expanded(child: _Angka(nilai: '$jumlahLunas/${kalender.length}', label: 'Periode lunas semua', warna: warnaUngu)),
            ],
          ),
          const SizedBox(height: 20),
          if (kalender.isEmpty)
            Text('Tambah anggota dulu, nanti kalendernya muncul di sini.', style: TextStyle(color: context.gaya.redup)),
          for (final MapEntry(key: judul, value: isi) in kelompok.entries.toList().reversed) ...[
            Text(judul, style: teks.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final p in isi) _Sel(periode: p, jenis: jenis)],
            ),
            const SizedBox(height: 18),
          ],
          if (kalender.isNotEmpty)
            const Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _Keterangan(ikon: Icons.local_fire_department, warna: warnaOranye, label: 'Lunas semua'),
                _Keterangan(ikon: Icons.circle_outlined, label: 'Ada yang bolong'),
                _Keterangan(ikon: Icons.hourglass_bottom, label: 'Sedang berjalan'),
              ],
            ),
        ],
      ),
    );
  }
}

class _Angka extends StatelessWidget {
  const _Angka({required this.nilai, required this.label, required this.warna});
  final String nilai;
  final String label;
  final Color warna;

  @override
  Widget build(BuildContext context) => KartuTebal(
    warna: warna,
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(nilai, style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: warnaHitam)),
        Text(label, style: const TextStyle(color: warnaHitam, fontWeight: FontWeight.w600, fontSize: 12)),
      ],
    ),
  );
}

class _Sel extends StatelessWidget {
  const _Sel({required this.periode, required this.jenis});
  final PeriodeStreak periode;
  final JenisPeriode jenis;

  @override
  Widget build(BuildContext context) {
    final a = awalPeriode(periode.kunci);
    final label = jenis == JenisPeriode.bulanan ? DateFormat('MMM', 'id_ID').format(a) : '${a.day}';
    final latar = switch (periode.status) {
      StatusStreak.lunas => warnaKuning,
      StatusStreak.bolong => context.gaya.belum,
      _ => context.gaya.kartu,
    };
    final Widget isi = switch (periode.status) {
      StatusStreak.lunas => const Icon(Icons.local_fire_department, color: warnaOranye, size: 26),
      StatusStreak.berjalan => Icon(Icons.hourglass_bottom, color: context.gaya.redup, size: 22),
      StatusStreak.bolong => Text(
        '${periode.lunas}/${periode.wajib}',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      StatusStreak.kosong => const Text('-'),
    };
    return Tooltip(
      message: '${labelPeriode(periode.kunci, jenis)}: ${periode.lunas}/${periode.wajib} lunas',
      triggerMode: TooltipTriggerMode.tap,
      child: Container(
        width: 56,
        height: 64,
        decoration: BoxDecoration(
          color: latar,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: periode.status == StatusStreak.lunas ? warnaHitam : context.gaya.garis, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            isi,
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: periode.status == StatusStreak.lunas ? warnaHitam : context.gaya.redup,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Keterangan extends StatelessWidget {
  const _Keterangan({required this.ikon, required this.label, this.warna});
  final IconData ikon;
  final Color? warna;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(ikon, size: 16, color: warna ?? context.gaya.redup),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(fontSize: 12, color: context.gaya.redup)),
    ],
  );
}
