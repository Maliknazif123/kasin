// Link laporan online: anggota bisa cek kas lewat browser tanpa install aplikasi.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/format/tanggal.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/kartu_tebal.dart';
import '../../anggota/data/anggota_repository.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../../transaksi/data/transaksi_repository.dart';
import '../data/laporan_online_repository.dart';
import '../domain/ringkasan_online.dart';

class LaporanOnlinePage extends ConsumerStatefulWidget {
  const LaporanOnlinePage({super.key});

  @override
  ConsumerState<LaporanOnlinePage> createState() => _LaporanOnlinePageState();
}

class _LaporanOnlinePageState extends ConsumerState<LaporanOnlinePage> {
  bool _sibuk = false;

  void _pesan(String teks) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _unggah() async {
    setState(() => _sibuk = true);
    try {
      final grup = ref.read(grupProvider).value!;
      final sekarang = ref.read(jamProvider)();
      final ringkasan = buatRingkasanOnline(
        grup: grup,
        anggota: await ref.read(anggotaRepositoryProvider).pantauSemua().first,
        semua: await ref.read(transaksiRepositoryProvider).pantauSemua().first,
        sekarang: sekarang,
      );
      await ref.read(laporanOnlineRepositoryProvider).unggah(ringkasan, sekarang);
      if (mounted) _pesan('Laporan online sudah diperbarui');
    } catch (e) {
      if (mounted) _pesan('$e');
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<void> _matikan() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Matikan link?'),
        content: const Text('Laporan dihapus dari server dan link lama tidak bisa dibuka lagi.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Matikan')),
        ],
      ),
    );
    if (yakin != true) return;
    setState(() => _sibuk = true);
    try {
      await ref.read(laporanOnlineRepositoryProvider).matikan();
      if (mounted) _pesan('Link laporan dimatikan');
    } catch (e) {
      if (mounted) _pesan('$e');
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kode = ref.watch(kodeLaporanProvider).value;
    final terakhir = DateTime.tryParse(ref.watch(terakhirUnggahProvider).value ?? '');
    final grup = ref.watch(grupProvider).value;
    final teks = Theme.of(context).textTheme;
    final link = kode == null ? null : linkLaporan(kode);

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan online')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          KartuTebal(
            warna: warnaLangit,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  link == null ? 'Biar anggota bisa cek sendiri' : 'Link aktif',
                  style: teks.titleLarge?.copyWith(color: warnaHitam, fontFamily: fontJudul, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  link ??
                      'Buat link laporan, lalu bagikan ke grup WA. Anggota bisa lihat saldo, siapa yang '
                          'sudah bayar, dan transaksi terbaru lewat browser. Tanpa install, tanpa login.',
                  style: const TextStyle(color: warnaHitam, height: 1.4),
                ),
                if (terakhir != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Terakhir diperbarui ${tanggalPendek(terakhir)}, '
                    '${terakhir.hour.toString().padLeft(2, '0')}.${terakhir.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(color: warnaHitam, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: warnaHitam,
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(fontFamily: fontTeks, fontWeight: FontWeight.w700),
                    ),
                    onPressed: _sibuk || grup == null ? null : _unggah,
                    icon: _sibuk
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(link == null ? Icons.link : Icons.sync),
                    label: Text(link == null ? 'Buat link laporan' : 'Perbarui sekarang'),
                  ),
                ),
              ],
            ),
          ),
          if (link != null) ...[
            const SizedBox(height: 16),
            KartuTebal(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.share),
                    title: const Text('Bagikan link'),
                    subtitle: const Text('Kirim ke grup WhatsApp'),
                    onTap: () => SharePlus.instance.share(
                      ShareParams(text: 'Cek laporan kas ${grup?.nama ?? ''} di sini ya: $link'),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.copy),
                    title: const Text('Salin link'),
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: link));
                      if (mounted) _pesan('Link disalin');
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.link_off),
                    title: const Text('Matikan link'),
                    subtitle: const Text('Hapus laporan dari server'),
                    onTap: _sibuk ? null : _matikan,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Yang ikut terkirim: nama grup, nama anggota, status iuran 4 periode terakhir, saldo, '
            'dan 20 transaksi terbaru. Data lain tetap di HP. Laporan tidak berubah sendiri, '
            'tekan "Perbarui sekarang" setelah mencatat.',
            style: TextStyle(color: context.gaya.redup, height: 1.4, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
