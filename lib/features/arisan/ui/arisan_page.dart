// Arisan: kocok pemenang secara acak dan lihat giliran siapa saja yang sudah dapat.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/avatar_anggota.dart';
import '../../../core/widgets/chip_status.dart';
import '../../../core/widgets/kartu_tebal.dart';
import '../../../core/widgets/kosong.dart';
import '../../anggota/data/anggota_repository.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../data/arisan_repository.dart';
import '../domain/arisan.dart';
import '../domain/jadwal.dart';
import '../../beranda/domain/statistik.dart';
import '../../iuran/domain/periode.dart';
import '../../transaksi/data/transaksi_repository.dart';
import '../../../core/providers.dart';
import 'kocok_page.dart';

class ArisanPage extends ConsumerWidget {
  const ArisanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grup = ref.watch(grupProvider).value;
    final anggota = ref.watch(anggotaProvider).value ?? const [];
    final undian = ref.watch(undianProvider).value ?? const [];
    final teks = Theme.of(context).textTheme;
    if (grup == null) return const SizedBox.shrink();
    final transaksi = ref.watch(transaksiProvider).value ?? const [];
    final jadwal = ref.watch(jadwalKocokProvider).value;
    final kini = ref.watch(jamProvider)();
    final kunci = kunciPeriode(kini, grup.periode);
    // Anggota yang sudah keluar tidak ikut kocokan dan tidak dihitung nomornya.
    final aktif = anggota.where((a) => aktifPada(a, kunci)).toList();
    final putaran = putaranAktif(undian, aktif);
    final menang = pemenangPutaran(undian, putaran);
    final sisa = nomorBelumMenang(aktif, undian, putaran);
    final jumlah = jumlahNomor(aktif);
    final nominal = nominalArisan(grup.iuran, jumlah);
    final namaAnggota = {for (final a in anggota) a.id: a};
    final belumSetor = belumBayar(anggota, transaksi, kunci);
    final wajibSetor = anggota.where((a) => wajibPada(a, kunci)).length;
    String? catatanMenang(UndianData u) => catatanNomorBerubah(
      nominal: u.nominal,
      iuran: grup.iuran,
      jumlahSekarang: jumlah,
      patungan: namaAnggota[u.anggotaId]?.bagian == 1,
    );
    final nominalBerubah = menang.any((u) => catatanMenang(u) != null);

    Future<void> kocokSekarang() async {
      if (belumSetor.isNotEmpty) {
        final lanjut = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Masih ada yang belum setor'),
            content: Text(
              '${belumSetor.map((a) => a.nama).join(', ')} belum setor ${labelPeriode(kunci, grup.periode)}. Tetap kocok sekarang?',
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Nanti dulu')),
              FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Tetap kocok')),
            ],
          ),
        );
        if (lanjut != true || !context.mounted) return;
      }
      await Navigator.push(
        context,
        MaterialPageRoute<bool>(builder: (_) => KocokPage(peserta: sisa, putaran: putaran, nominal: nominal)),
      );
    }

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
                    ChipStatus('${jumlah - sisa.length}/$jumlah DAPAT', latar: warnaHitam, warnaTeks: warnaLime),
                  ],
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(rupiah(nominal), style: teks.displaySmall?.copyWith(color: warnaHitam)),
                ),
                Text(
                  'buat pemenang (${rupiah(grup.iuran)} x $jumlah nomor)',
                  style: const TextStyle(color: warnaHitam, fontSize: 13),
                ),
                const SizedBox(height: 10),
                _BarisInfo(
                  ikon: belumSetor.isEmpty ? Icons.check_circle : Icons.pending_outlined,
                  teks: belumSetor.isEmpty
                      ? 'Setoran ${labelPeriode(kunci, grup.periode)}: semua lunas'
                      : 'Setoran ${labelPeriode(kunci, grup.periode)}: ${wajibSetor - belumSetor.length}/$wajibSetor lunas',
                ),
                if (nominalBerubah)
                  const _BarisInfo(
                    ikon: Icons.info_outline,
                    teks: 'Jumlah nomor berubah (ada anggota baru). Yang sudah dapat tetap sesuai nomor waktu dikocok.',
                  ),
                _BarisInfo(
                  ikon: Icons.event_outlined,
                  teks: jadwal == null ? 'Atur jadwal kocok (opsional)' : 'Jadwal kocok: tiap tanggal $jadwal',
                  onTap: () => _aturJadwal(context, ref, jadwal),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: warnaHitam, foregroundColor: Colors.white),
                    onPressed: sisa.isEmpty ? null : kocokSekarang,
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
                keterangan: [
                  tanggalPendek(u.tanggal),
                  rupiah(u.nominal),
                  ?catatanMenang(u),
                ].join(' · '),
                selesai: true,
                onBatal: i == menang.length - 1
                    ? () async {
                        final repo = ref.read(arisanRepositoryProvider);
                        // Nomor patungan tersimpan dua baris: batalkan keduanya.
                        final sebelum = i > 0 ? menang[i - 1] : null;
                        final pasangan = sebelum != null &&
                                sebelum.nominal == u.nominal &&
                                sebelum.tanggal == u.tanggal &&
                                namaAnggota[sebelum.anggotaId]?.bagian == 1 &&
                                namaAnggota[u.anggotaId]?.bagian == 1
                            ? sebelum
                            : null;
                        await repo.hapus(u.id);
                        if (pasangan != null) await repo.hapus(pasangan.id);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: const Text('Hasil kocokan dibatalkan'),
                              action: SnackBarAction(
                                label: 'Kembalikan',
                                onPressed: () async {
                                  if (pasangan != null) await repo.pulihkan(pasangan);
                                  await repo.pulihkan(u);
                                },
                              ),
                            ),
                          );
                      }
                    : null,
              ),
            ),
          const SizedBox(height: 14),
          Text('Belum dapat', style: teks.titleLarge),
          const SizedBox(height: 8),
          if (sisa.isEmpty && aktif.isNotEmpty) const Kosong(pesan: 'Semua sudah dapat.', ikon: Icons.celebration_outlined),
          for (final n in sisa)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _BarisGiliran(
                anggota: n.anggota.first,
                nama: n.nama,
                keterangan: n.anggota.length > 1
                    ? 'Patungan setengah-setengah'
                    : (n.anggota.first.bagian >= 4 ? 'Nomor dobel' : 'Ikut kocokan berikutnya'),
                selesai: false,
              ),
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
  const _BarisGiliran({
    required this.anggota,
    required this.keterangan,
    required this.selesai,
    this.urutan,
    this.onBatal,
    this.nama,
  });

  final AnggotaData? anggota;
  final String? nama;
  final String keterangan;
  final bool selesai;
  final int? urutan;
  final VoidCallback? onBatal;

  @override
  Widget build(BuildContext context) {
    final nama = this.nama ?? anggota?.nama ?? 'Anggota dihapus';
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

class _BarisInfo extends StatelessWidget {
  const _BarisInfo({required this.ikon, required this.teks, this.onTap});
  final IconData ikon;
  final String teks;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(ikon, size: 18, color: warnaHitam),
          const SizedBox(width: 8),
          Expanded(child: Text(teks, style: const TextStyle(color: warnaHitam, fontWeight: FontWeight.w600))),
          if (onTap != null) const Icon(Icons.edit_outlined, size: 16, color: warnaHitam),
        ],
      ),
    ),
  );
}

Future<void> _aturJadwal(BuildContext context, WidgetRef ref, int? sekarang) async {
  final pilih = await showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kocok tiap tanggal berapa?', style: Theme.of(c).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text('Sehari sebelumnya, bendahara dan anggota dapat pengingat di aplikasi.'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var t = 1; t <= 28; t++)
                  ChoiceChip(label: Text('$t'), selected: t == sekarang, onSelected: (_) => Navigator.pop(c, t)),
              ],
            ),
            const SizedBox(height: 8),
            TextButton(onPressed: () => Navigator.pop(c, 0), child: const Text('Tanpa jadwal')),
          ],
        ),
      ),
    ),
  );
  if (pilih == null) return;
  final repo = ref.read(pengaturanRepositoryProvider);
  if (pilih == 0) {
    await repo.hapus(kunciJadwalKocok);
  } else {
    await repo.simpan(kunciJadwalKocok, '$pilih');
  }
}
