// Rekap bulanan "Kas Wrapped": kartu yang enak di-screenshot dan dibagikan.

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/format/rupiah.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../anggota/data/anggota_repository.dart';
import '../../beranda/domain/statistik.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../../transaksi/data/transaksi_repository.dart';
import '../domain/rekap.dart';

class RekapPage extends ConsumerStatefulWidget {
  const RekapPage({super.key});

  @override
  ConsumerState<RekapPage> createState() => _RekapPageState();
}

class _RekapPageState extends ConsumerState<RekapPage> {
  late DateTime _bulan = () {
    final s = ref.read(jamProvider)();
    return DateTime(s.year, s.month);
  }();
  final _kunciKartu = GlobalKey();
  bool _membagikan = false;

  /// Bagikan kartu Wrapped sebagai gambar PNG, ditemani teks rekapnya.
  Future<void> _bagikan(String teks) async {
    if (_membagikan) return;
    setState(() => _membagikan = true);
    try {
      final batas = _kunciKartu.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      final gambar = await batas?.toImage(pixelRatio: 3);
      final data = await gambar?.toByteData(format: ui.ImageByteFormat.png);
      final nama = 'kas-wrapped-${_bulan.year}-${_bulan.month.toString().padLeft(2, '0')}.png';
      await SharePlus.instance.share(
        ShareParams(
          text: teks,
          files: data == null ? null : [XFile.fromData(data.buffer.asUint8List(), mimeType: 'image/png', name: nama)],
          fileNameOverrides: data == null ? null : [nama],
        ),
      );
    } catch (_) {
      await SharePlus.instance.share(ShareParams(text: teks));
    } finally {
      if (mounted) setState(() => _membagikan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final grup = ref.watch(grupProvider).value;
    final semua = ref.watch(transaksiProvider).value ?? const [];
    final anggota = ref.watch(anggotaProvider).value ?? const [];
    if (grup == null) return const SizedBox.shrink();
    final r = hitungRekap(_bulan, semua, anggota);
    final saldo = hitungSaldo(semua, saldoAwal: grup.saldoAwal);
    final teksBagi = teksRekap(r, grup.nama, saldo);
    final namaBulanBesar = DateFormatBulan.nama(_bulan);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Row(
              children: [
                IconButton.outlined(
                  tooltip: 'Bulan sebelumnya',
                  onPressed: () => setState(() => _bulan = DateTime(_bulan.year, _bulan.month - 1)),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    '$namaBulanBesar ${_bulan.year}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton.outlined(
                  tooltip: 'Bulan berikutnya',
                  onPressed: () => setState(() => _bulan = DateTime(_bulan.year, _bulan.month + 1)),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 14),
            RepaintBoundary(
              key: _kunciKartu,
              child: ColoredBox(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 6, 6),
                  child: _KartuWrapped(rekap: r, grup: grup.nama, saldo: saldo, namaBulan: namaBulanBesar),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Tekan Bagikan: kartu ini terkirim sebagai gambar plus teks rekapnya.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: context.gaya.redup),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: teksBagi));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(const SnackBar(content: Text('Rekap disalin')));
                    },
                    child: const Text('Salin rekap'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _membagikan ? null : () => _bagikan(teksBagi),
                    icon: const Icon(Icons.image_outlined),
                    label: const Text('Bagikan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Nama bulan lengkap dalam bahasa Indonesia tanpa butuh locale tambahan.
abstract final class DateFormatBulan {
  static const _nama = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', //
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];
  static String nama(DateTime t) => _nama[t.month - 1];
}

class _KartuWrapped extends StatelessWidget {
  const _KartuWrapped({required this.rekap, required this.grup, required this.saldo, required this.namaBulan});

  final Rekap rekap;
  final String grup;
  final int saldo;
  final String namaBulan;

  @override
  Widget build(BuildContext context) {
    final r = rekap;
    final teks = Theme.of(context).textTheme;
    final perubahan = r.perubahanPersen;
    final besar = r.pengeluaranTerbesar;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: warnaHitam,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: warnaHitam, width: 2),
      ),
      child: Stack(
        children: [
          const Positioned(
            top: -80,
            right: -90,
            child: SizedBox(
              width: 220,
              height: 220,
              child: DecoratedBox(decoration: BoxDecoration(color: warnaUngu, shape: BoxShape.circle)),
            ),
          ),
          Positioned(
            top: 230,
            left: -50,
            child: Transform.rotate(
              angle: 0.32,
              child: const SizedBox(
                width: 100,
                height: 100,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: warnaOranye, borderRadius: BorderRadius.all(Radius.circular(26))),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: warnaLime, borderRadius: BorderRadius.circular(99)),
                  child: Text(
                    'KAS WRAPPED · ${namaBulan.toUpperCase()}',
                    style: const TextStyle(color: warnaHitam, fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 12),
                Text(judulRekap(r, grup), style: teks.headlineLarge?.copyWith(color: Colors.white)),
                const SizedBox(height: 14),
                _Stat(
                  warna: warnaLime,
                  label: 'Kas yang masuk',
                  nilai: rupiah(r.masuk),
                  besar: true,
                  catatan: perubahan == null
                      ? '${r.jumlahTransaksi} transaksi bulan ini'
                      : '${perubahan >= 0 ? 'Naik' : 'Turun'} ${perubahan.abs()}% dari bulan lalu',
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _Stat(
                        warna: Colors.white,
                        label: 'Kepakai buat',
                        nilai: rupiah(r.keluar),
                        catatan: '${r.jumlahPengeluaran} pengeluaran',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Stat(warna: warnaUngu, label: 'Saldo sekarang', nilai: rupiah(saldo), catatan: 'total kas grup'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _Sorotan(
                  warna: warnaPink,
                  ikon: Icons.emoji_events_outlined,
                  label: 'Anggota paling rajin',
                  isi: r.palingRajin == null ? 'Belum ada' : '${r.palingRajin!.nama}, ${r.jumlahBayarPalingRajin}x bayar',
                ),
                const SizedBox(height: 10),
                _Sorotan(
                  warna: warnaKuning,
                  ikon: Icons.receipt_long_outlined,
                  label: 'Pengeluaran terbesar',
                  isi: besar == null
                      ? 'Belum ada'
                      : '${besar.catatan.isEmpty ? 'Pengeluaran' : besar.catatan}, ${rupiah(besar.nominal)}',
                ),
                const SizedBox(height: 14),
                const Center(
                  child: Text('dibuat pakai Kaskuy', style: TextStyle(color: Color(0xFF9A9A9A), fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.warna, required this.label, required this.nilai, required this.catatan, this.besar = false});

  final Color warna;
  final String label;
  final String nilai;
  final String catatan;
  final bool besar;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: warnaHitam, fontSize: 12, fontWeight: FontWeight.w600)),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(nilai, style: (besar ? teks.headlineLarge : teks.titleLarge)?.copyWith(color: warnaHitam)),
          ),
          Text(catatan, style: const TextStyle(color: warnaHitam, fontSize: 12)),
        ],
      ),
    );
  }
}

class _Sorotan extends StatelessWidget {
  const _Sorotan({required this.warna, required this.ikon, required this.label, required this.isi});

  final Color warna;
  final IconData ikon;
  final String label;
  final String isi;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF333333), width: 2),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(14)),
            child: Icon(ikon, color: warnaHitam),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Color(0xFFBDBDBD), fontSize: 12)),
                Text(isi, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
