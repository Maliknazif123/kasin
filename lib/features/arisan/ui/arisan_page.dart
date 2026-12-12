// Arisan: kocok pemenang secara acak dan lihat giliran siapa saja yang sudah dapat.

import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/avatar_anggota.dart';
import '../../../core/widgets/chip_status.dart';
import '../../../core/widgets/kartu_tebal.dart';
import '../../../core/widgets/kosong.dart';
import '../../anggota/data/anggota_repository.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../../tagih/domain/pesan_tagih.dart';
import '../data/arisan_repository.dart';
import '../domain/arisan.dart';

class ArisanPage extends ConsumerWidget {
  const ArisanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grup = ref.watch(grupProvider).value;
    final anggota = ref.watch(anggotaProvider).value ?? const [];
    final undian = ref.watch(undianProvider).value ?? const [];
    final teks = Theme.of(context).textTheme;
    if (grup == null) return const SizedBox.shrink();
    final putaran = putaranAktif(undian, anggota);
    final menang = pemenangPutaran(undian, putaran);
    final sisa = belumMenang(anggota, undian, putaran);
    final nominal = nominalArisan(grup.iuran, anggota.length);
    final namaAnggota = {for (final a in anggota) a.id: a};

    return Scaffold(
      appBar: AppBar(title: const Text('Arisan')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 32 + MediaQuery.paddingOf(context).bottom),
        children: [
          KartuTebal(
            warna: warnaUngu,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Putaran $putaran',
                        style: const TextStyle(color: warnaHitam, fontWeight: FontWeight.w600),
                      ),
                    ),
                    ChipStatus('${menang.length}/${anggota.length} DAPAT', latar: warnaHitam, warnaTeks: warnaLime),
                  ],
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(rupiah(nominal), style: teks.displaySmall?.copyWith(color: warnaHitam)),
                ),
                Text(
                  'buat pemenang (${rupiah(grup.iuran)} x ${anggota.length} anggota)',
                  style: const TextStyle(color: warnaHitam, fontSize: 13),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: warnaHitam, foregroundColor: Colors.white),
                    onPressed: sisa.isEmpty
                        ? null
                        : () => showDialog<void>(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => _DialogKocok(peserta: sisa, putaran: putaran, nominal: nominal),
                          ),
                    icon: const Icon(Icons.casino_outlined),
                    label: Text(sisa.isEmpty ? 'Tambah anggota dulu' : 'Kocok pemenang'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Sudah dapat', style: teks.titleLarge),
          const SizedBox(height: 8),
          if (menang.isEmpty) const Kosong(pesan: 'Belum ada yang dapat di putaran ini.', ikon: Icons.casino_outlined),
          for (final (i, u) in menang.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _BarisGiliran(
                urutan: i + 1,
                anggota: namaAnggota[u.anggotaId],
                keterangan: '${tanggalPendek(u.tanggal)} · ${rupiah(u.nominal)}',
                selesai: true,
                onBatal: i == menang.length - 1
                    ? () async {
                        final repo = ref.read(arisanRepositoryProvider);
                        await repo.hapus(u.id);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: const Text('Hasil kocokan dibatalkan'),
                              action: SnackBarAction(label: 'Kembalikan', onPressed: () => repo.pulihkan(u)),
                            ),
                          );
                      }
                    : null,
              ),
            ),
          const SizedBox(height: 14),
          Text('Belum dapat', style: teks.titleLarge),
          const SizedBox(height: 8),
          if (sisa.isEmpty && anggota.isNotEmpty) const Kosong(pesan: 'Semua sudah dapat.', ikon: Icons.celebration_outlined),
          for (final a in sisa)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _BarisGiliran(anggota: a, keterangan: 'Ikut kocokan berikutnya', selesai: false),
            ),
          if (undian.any((u) => u.putaran < putaran)) ...[
            const SizedBox(height: 14),
            Text(
              'Putaran sebelumnya: ${undian.where((u) => u.putaran < putaran).map((u) => u.putaran).toSet().length} selesai',
              style: TextStyle(color: context.gaya.redup, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }
}

class _BarisGiliran extends StatelessWidget {
  const _BarisGiliran({required this.anggota, required this.keterangan, required this.selesai, this.urutan, this.onBatal});

  final AnggotaData? anggota;
  final String keterangan;
  final bool selesai;
  final int? urutan;
  final VoidCallback? onBatal;

  @override
  Widget build(BuildContext context) {
    final nama = anggota?.nama ?? 'Anggota dihapus';
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
      decoration: BoxDecoration(
        color: context.gaya.kartu,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.gaya.garis, width: 2),
      ),
      child: Row(
        children: [
          AvatarAnggota(nama: nama, warna: Color(anggota?.warna ?? 0xFFDDDDDD), avatar: anggota?.avatar),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nama, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                Text(keterangan, style: TextStyle(fontSize: 12, color: context.gaya.redup)),
              ],
            ),
          ),
          if (urutan != null) ChipStatus('#$urutan', latar: warnaHitam, warnaTeks: warnaLime),
          if (onBatal != null)
            IconButton(tooltip: 'Batalkan hasil kocokan', onPressed: onBatal, icon: const Icon(Icons.undo))
          else
            const SizedBox(width: 8),
        ],
      ),
    );
  }
}

/// Dialog kocokan: nama berganti-ganti cepat lalu berhenti di pemenang.
class _DialogKocok extends ConsumerStatefulWidget {
  const _DialogKocok({required this.peserta, required this.putaran, required this.nominal});

  final List<AnggotaData> peserta;
  final int putaran;
  final int nominal;

  @override
  ConsumerState<_DialogKocok> createState() => _DialogKocokState();
}

class _DialogKocokState extends ConsumerState<_DialogKocok> {
  late AnggotaData _tampil = widget.peserta.first;
  AnggotaData? _pemenang;
  Timer? _timer;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _mulai();
  }

  void _mulai() {
    final hasil = kocok(widget.peserta);
    final acak = Random();
    var putar = 0;
    const total = 18;
    _pemenang = null;
    void langkah() {
      putar++;
      if (putar >= total) {
        HapticFeedback.mediumImpact();
        setState(() {
          _tampil = hasil;
          _pemenang = hasil;
        });
        return;
      }
      setState(() => _tampil = widget.peserta[acak.nextInt(widget.peserta.length)]);
      // Makin lama makin pelan, seperti undian sungguhan.
      _timer = Timer(Duration(milliseconds: 60 + putar * 12), langkah);
    }

    langkah();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _simpan() async {
    final p = _pemenang!;
    setState(() => _menyimpan = true);
    await ref
        .read(arisanRepositoryProvider)
        .simpanPemenang(anggotaId: p.id, putaran: widget.putaran, nominal: widget.nominal, tanggal: ref.read(jamProvider)());
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _umumkan() async {
    final p = _pemenang!;
    final grup = ref.read(grupProvider).value;
    final pesan = pesanPemenang(
      grup: grup?.nama ?? '',
      pemenang: p.nama,
      putaran: widget.putaran,
      nominal: widget.nominal,
      sisa: [for (final a in widget.peserta) if (a.id != p.id) a.nama],
    );
    final bisa = await launchUrl(tautanWhatsApp(pesan), mode: LaunchMode.externalApplication);
    if (!bisa) await Clipboard.setData(ClipboardData(text: pesan));
  }

  @override
  Widget build(BuildContext context) {
    final selesai = _pemenang != null;
    final teks = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(selesai ? 'Selamat!' : 'Lagi dikocok...', textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: selesai ? warnaLime : context.gaya.kartu,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: warnaHitam, width: 2),
              boxShadow: [BoxShadow(color: context.gaya.garis, offset: const Offset(4, 4))],
            ),
            child: Column(
              children: [
                AvatarAnggota(nama: _tampil.nama, warna: Color(_tampil.warna), avatar: _tampil.avatar, ukuran: 64),
                const SizedBox(height: 10),
                Text(
                  _tampil.nama,
                  textAlign: TextAlign.center,
                  style: teks.headlineMedium?.copyWith(color: selesai ? warnaHitam : null),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            selesai ? 'dapat ${rupiah(widget.nominal)} di putaran ${widget.putaran}' : '${widget.peserta.length} peserta',
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: selesai
          ? [
              TextButton(onPressed: _menyimpan ? null : () => setState(_mulai), child: const Text('Kocok ulang')),
              TextButton(onPressed: _umumkan, child: const Text('Umumkan')),
              FilledButton(onPressed: _menyimpan ? null : _simpan, child: const Text('Simpan')),
            ]
          : [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal'))],
    );
  }
}
