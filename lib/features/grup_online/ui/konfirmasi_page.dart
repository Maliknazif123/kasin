// Konfirmasi pembayaran: bendahara cek bukti lalu terima atau tolak.

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/avatar_anggota.dart';
import '../../../core/widgets/kartu_tebal.dart';
import '../../../core/widgets/kosong.dart';
import '../../anggota/data/anggota_repository.dart';
import '../../iuran/domain/periode.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../data/sinkron_grup.dart';
import '../domain/pengajuan.dart';

class KonfirmasiPage extends ConsumerStatefulWidget {
  const KonfirmasiPage({super.key});

  @override
  ConsumerState<KonfirmasiPage> createState() => _KonfirmasiPageState();
}

class _KonfirmasiPageState extends ConsumerState<KonfirmasiPage> {
  final _proses = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(sinkronGrupProvider.notifier).segarkan());
  }

  Future<void> _aksi(Pengajuan p, Future<void> Function() kerja, String pesan) async {
    setState(() => _proses.add(p.id));
    try {
      await kerja();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _proses.remove(p.id));
    }
  }

  Future<void> _tolak(Pengajuan p, String nama) async {
    final alasan = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Tolak pembayaran $nama?'),
        content: TextField(
          controller: alasan,
          maxLength: 100,
          decoration: const InputDecoration(labelText: 'Alasan (opsional)', hintText: 'misal: transfer belum masuk'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Tolak')),
        ],
      ),
    );
    if (ok == true) {
      await _aksi(p, () => ref.read(sinkronGrupProvider.notifier).tolak(p, alasan.text), 'Pembayaran $nama ditolak');
    }
    alasan.dispose();
  }

  void _lihatBukti(String bukti) => showDialog<void>(
    context: context,
    builder: (c) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: InteractiveViewer(child: Image.memory(base64Decode(bukti))),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final sinkron = ref.watch(sinkronGrupProvider);
    final anggota = {for (final a in ref.watch(anggotaProvider).value ?? const <AnggotaData>[]) a.id: a};
    final jenis = ref.watch(grupProvider).value?.periode ?? JenisPeriode.bulanan;

    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi bayar')),
      body: RefreshIndicator(
        onRefresh: () => ref.read(sinkronGrupProvider.notifier).segarkan(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 8, 16, 32 + MediaQuery.paddingOf(context).bottom),
          children: [
            if (sinkron.sibuk && sinkron.menunggu.isEmpty)
              const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
            else if (sinkron.menunggu.isEmpty)
              const Kosong(ikon: Icons.task_alt, pesan: 'Semua sudah dicek. Pengajuan baru dari anggota akan muncul di sini.'),
            for (final p in sinkron.menunggu)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Builder(
                  builder: (context) {
                    final a = anggota[p.anggotaId];
                    final nama = a?.nama ?? 'Anggota';
                    final sibuk = _proses.contains(p.id);
                    return KartuTebal(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              AvatarAnggota(nama: nama, warna: Color(a?.warna ?? 0xFFDDDDDD), avatar: a?.avatar, ukuran: 44),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(nama, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                                    Text(
                                      'Iuran ${labelPeriode(p.periode, jenis)} · dikirim ${tanggalPendek(p.dibuat.toLocal())}',
                                      style: TextStyle(color: context.gaya.redup, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              Text(rupiah(p.nominal), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                            ],
                          ),
                          if (p.catatan.isNotEmpty) ...[const SizedBox(height: 8), Text('“${p.catatan}”')],
                          if (p.bukti.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: () => _lihatBukti(p.bukti),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.memory(base64Decode(p.bukti), height: 160, fit: BoxFit.cover),
                              ),
                            ),
                          ],
                          if (a == null) ...[
                            const SizedBox(height: 8),
                            Text('Anggota ini sudah dihapus dari daftar.', style: TextStyle(color: context.gaya.redup)),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: sibuk ? null : () => _tolak(p, nama),
                                  child: const Text('Tolak'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton(
                                  onPressed: sibuk || a == null
                                      ? null
                                      : () => _aksi(p, () => ref.read(sinkronGrupProvider.notifier).terima(p), '$nama lunas ✓'),
                                  child: Text(sibuk ? '...' : 'Terima'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            if (sinkron.galat != null) Text(sinkron.galat!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ),
      ),
    );
  }
}
