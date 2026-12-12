// Anggota: tandai siapa yang sudah bayar iuran, dan tagih yang belum.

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
import '../../beranda/domain/statistik.dart';
import '../../beranda/ui/beranda_page.dart';
import '../../iuran/domain/periode.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../../tagih/domain/pesan_tagih.dart';
import '../../transaksi/data/transaksi_repository.dart';
import '../../avatar/ui/editor_avatar_page.dart';
import '../data/anggota_repository.dart';

class AnggotaPage extends ConsumerStatefulWidget {
  const AnggotaPage({super.key});

  @override
  ConsumerState<AnggotaPage> createState() => _AnggotaPageState();
}

class _AnggotaPageState extends ConsumerState<AnggotaPage> {
  /// Periode yang sedang dilihat. Null = periode sekarang.
  String? _kunci;
  bool _modeAtur = false;
  final _namaBaru = TextEditingController();

  @override
  void dispose() {
    _namaBaru.dispose();
    super.dispose();
  }

  Future<void> _bukaWa(String pesan, {String? nomor}) async {
    final berhasil = await launchUrl(tautanWhatsApp(pesan, nomor: nomor), mode: LaunchMode.externalApplication);
    if (!berhasil && mounted) {
      await Clipboard.setData(ClipboardData(text: pesan));
      if (!mounted) return;
      _info('WhatsApp tidak bisa dibuka. Pesannya sudah disalin, tinggal paste.');
    }
  }

  void _info(String teks, {SnackBarAction? aksi}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks), action: aksi));
  }

  Future<void> _tambah(InfoGrup grup) async {
    final nama = _namaBaru.text.trim();
    if (nama.isEmpty) return;
    final sekarang = ref.read(jamProvider)();
    await ref.read(anggotaRepositoryProvider).tambah(nama, sejak: kunciPeriode(sekarang, grup.periode));
    _namaBaru.clear();
    _info('$nama ditambahkan');
  }

  static const _kunciAvatar = '\u0000avatar';

  Future<void> _ubahNama(AnggotaData a) async {
    final c = TextEditingController(text: a.nama);
    final nomor = TextEditingController(text: a.nomorWa ?? '');
    final baru = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah anggota'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: c,
              autofocus: true,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: nomor,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor WhatsApp (opsional)',
                hintText: '0812xxxx',
                helperText: 'Biar tombol tagih langsung buka chat dia',
              ),
              onSubmitted: (_) => Navigator.pop(context, c.text),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, _kunciAvatar), child: const Text('Ubah avatar')),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, c.text), child: const Text('Simpan')),
        ],
      ),
    );
    final nomorBaru = nomor.text;
    // Tunggu animasi tutup dialog selesai sebelum controller dibuang.
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      c.dispose();
      nomor.dispose();
    });
    final repo = ref.read(anggotaRepositoryProvider);
    if (baru == _kunciAvatar) {
      if (!mounted) return;
      final avatar = await bukaEditorAvatar(context, awal: a.avatar, judul: 'Avatar ${a.nama}');
      if (avatar != null) await repo.ubahAvatar(a.id, avatar);
      return;
    }
    if (baru == null) return;
    if (baru.trim().isNotEmpty) await repo.ubahNama(a.id, baru);
    if (nomorBaru.trim().isNotEmpty && rapikanNomorWa(nomorBaru) == null) {
      _info('Nomor WA kurang tepat, contoh: 081234567890');
      return;
    }
    await repo.ubahNomorWa(a.id, nomorBaru.trim().isEmpty ? null : rapikanNomorWa(nomorBaru));
  }

  /// Salin pesan tagihan lalu buka grup WhatsApp lewat link undangannya.
  Future<void> _bukaGrupWa(String pesan) async {
    final pengaturan = ref.read(pengaturanRepositoryProvider);
    var link = await pengaturan.baca(kunciLinkGrupWa);
    if (link == null || !linkGrupWaValid(link)) {
      if (!mounted) return;
      link = await _mintaLinkGrup();
      if (link == null) return;
      await pengaturan.simpan(kunciLinkGrupWa, link);
    }
    await Clipboard.setData(ClipboardData(text: pesan));
    final bisa = await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
    if (!mounted) return;
    _info(
      bisa ? 'Pesan sudah disalin. Tempel di grup ya!' : 'Grup WA tidak bisa dibuka. Pesannya sudah disalin.',
      aksi: SnackBarAction(label: 'Ganti link', onPressed: () => pengaturan.hapus(kunciLinkGrupWa)),
    );
  }

  Future<String?> _mintaLinkGrup() async {
    final c = TextEditingController();
    final hasil = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Link grup WhatsApp'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Di WhatsApp: buka grup, ketuk nama grup, Undang lewat link, lalu Salin link. Tempel di sini.'),
            const SizedBox(height: 12),
            TextField(
              controller: c,
              autofocus: true,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(hintText: 'https://chat.whatsapp.com/...'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('Simpan')),
        ],
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), c.dispose);
    if (hasil == null) return null;
    if (!linkGrupWaValid(hasil)) {
      _info('Link-nya harus diawali https://chat.whatsapp.com/');
      return null;
    }
    return hasil;
  }

  Future<void> _hapus(AnggotaData a) async {
    final repo = ref.read(anggotaRepositoryProvider);
    await repo.hapus(a.id);
    _info('${a.nama} dihapus dari anggota', aksi: SnackBarAction(label: 'Batal', onPressed: () => repo.pulihkan(a)));
  }

  Future<void> _toggle(AnggotaData a, InfoGrup grup, String kunci, bool sudah, List<AnggotaData> semuaAnggota) async {
    final repo = ref.read(transaksiRepositoryProvider);
    if (sudah) {
      await repo.batalIuran(anggotaId: a.id, kunci: kunci);
      _info('${a.nama} batal lunas');
      return;
    }
    HapticFeedback.lightImpact();
    await repo.bayarIuran(
      anggota: a,
      kunci: kunci,
      jenis: grup.periode,
      nominal: grup.iuran,
      sekarang: ref.read(jamProvider)(),
    );
    final semua = await ref.read(transaksiRepositoryProvider).pantauSemua().first;
    final sisa = belumBayar(semuaAnggota, semua, kunci).length;
    _info(sisa == 0 ? 'Semua lunas! Kas aman.' : 'Mantap, ${a.nama} lunas! Sisa $sisa orang.');
  }

  @override
  Widget build(BuildContext context) {
    final grup = ref.watch(grupProvider).value;
    final anggota = ref.watch(anggotaProvider).value ?? const [];
    final semua = ref.watch(transaksiProvider).value ?? const [];
    if (grup == null) return const SizedBox.shrink();
    final sekarang = ref.watch(jamProvider)();
    final kunci = _kunci ?? kunciPeriode(sekarang, grup.periode);
    final sudah = iuranPeriode(semua, kunci);
    final wajib = wajibBayar(anggota, kunci);
    final belum = belumBayar(anggota, semua, kunci);
    final lunas = wajib.length - belum.length;
    final sebut = sebutPeriode(kunci, grup.periode, sekarang);
    final teks = Theme.of(context).textTheme;
    final pesanGrupTeks = pesanGrup(belum: [for (final a in belum) a.nama], grup: grup.nama, iuran: grup.iuran, periode: sebut);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Text('Iuran $sebut', style: teks.headlineSmall),
            Text(
              '${rupiah(grup.iuran)} per orang · ${anggota.length} anggota',
              style: TextStyle(color: context.gaya.redup, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton.outlined(
                  tooltip: 'Periode sebelumnya',
                  onPressed: () => setState(() => _kunci = geserPeriode(kunci, grup.periode, -1)),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    labelPeriode(kunci, grup.periode),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton.outlined(
                  tooltip: 'Periode berikutnya',
                  onPressed: () => setState(() => _kunci = geserPeriode(kunci, grup.periode, 1)),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 12),
            KartuTebal(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: warnaLime,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: warnaHitam, width: 2),
                    ),
                    child: Text('$lunas/${wajib.length}', style: teks.titleLarge?.copyWith(color: warnaHitam)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          wajib.isEmpty
                              ? 'Tambah anggota dulu yuk'
                              : belum.isEmpty
                              ? 'Semua lunas, kas aman!'
                              : '${belum.length} orang lagi, dikit lagi lunas',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        BilahProgres(persen: wajib.isEmpty ? 0 : (lunas * 100 / wajib.length).round(), tinggi: 10),
                        const SizedBox(height: 4),
                        Text(
                          'Ketuk nama buat tandai lunas atau batal',
                          style: TextStyle(fontSize: 12, color: context.gaya.redup),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: Text('Anggota', style: teks.titleLarge)),
                TextButton(
                  onPressed: () => setState(() => _modeAtur = !_modeAtur),
                  child: Text(_modeAtur ? 'Selesai' : 'Atur anggota'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (anggota.isEmpty) const Kosong(pesan: 'Belum ada anggota.', ikon: Icons.group_outlined),
            for (final a in anggota)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _BarisAnggota(
                  anggota: a,
                  bayar: sudah[a.id],
                  wajib: a.sejak.compareTo(kunci) <= 0,
                  modeAtur: _modeAtur,
                  onTap: () => _toggle(a, grup, kunci, sudah.containsKey(a.id), anggota),
                  onTagih: () => _bukaWa(
                    pesanSatuOrang(nama: a.nama, grup: grup.nama, iuran: grup.iuran, periode: sebut),
                    nomor: a.nomorWa,
                  ),
                  onUbah: () => _ubahNama(a),
                  onHapus: () => _hapus(a),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _namaBaru,
                    maxLength: 40,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Tambah anggota', hintText: 'Nama anggota', counterText: ''),
                    onSubmitted: (_) => _tambah(grup),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(onPressed: () => _tambah(grup), child: const Text('Tambah')),
              ],
            ),
            if (belum.isNotEmpty) ...[
              const SizedBox(height: 20),
              KartuTebal(
                warna: warnaUngu,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pesan tagihan buat grup',
                      style: TextStyle(color: warnaHitam, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Text(pesanGrupTeks, style: const TextStyle(color: warnaHitam, height: 1.4)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(backgroundColor: warnaHitam, foregroundColor: Colors.white),
                            onPressed: () async {
                              await Clipboard.setData(ClipboardData(text: pesanGrupTeks));
                              _info('Disalin, tinggal paste di WA');
                            },
                            child: const Text('Salin pesan'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: warnaHitam),
                            onPressed: () => _bukaGrupWa(pesanGrupTeks),
                            child: const Text('Kirim ke grup WA'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BarisAnggota extends StatelessWidget {
  const _BarisAnggota({
    required this.anggota,
    required this.bayar,
    required this.wajib,
    required this.modeAtur,
    required this.onTap,
    required this.onTagih,
    required this.onUbah,
    required this.onHapus,
  });

  final AnggotaData anggota;
  final TransaksiData? bayar;

  /// false kalau anggota baru bergabung setelah periode ini.
  final bool wajib;
  final bool modeAtur;
  final VoidCallback onTap;
  final VoidCallback onTagih;
  final VoidCallback onUbah;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    final lunas = bayar != null;
    final keterangan = lunas
        ? 'Bayar ${tanggalPendek(bayar!.tanggal)}'
        : wajib
        ? 'Belum bayar'
        : 'Belum gabung di periode ini';
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: lunas || !wajib ? context.gaya.kartu : context.gaya.belum,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.gaya.garis, width: 2),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: modeAtur ? onUbah : onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
            child: Row(
              children: [
                AvatarAnggota(nama: anggota.nama, warna: Color(anggota.warna), avatar: anggota.avatar),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(anggota.nama, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      Text(keterangan, style: TextStyle(fontSize: 12, color: context.gaya.redup)),
                    ],
                  ),
                ),
                if (modeAtur) ...[
                  IconButton(tooltip: 'Ubah nama ${anggota.nama}', onPressed: onUbah, icon: const Icon(Icons.edit_outlined)),
                  IconButton(tooltip: 'Hapus ${anggota.nama}', onPressed: onHapus, icon: const Icon(Icons.delete_outline)),
                ] else ...[
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                    child: lunas
                        ? const ChipStatus('LUNAS', key: ValueKey('lunas'), latar: warnaHitam, warnaTeks: warnaLime)
                        : ChipStatus(
                            wajib ? 'BELUM' : 'BARU',
                            key: const ValueKey('belum'),
                            latar: wajib ? warnaOranye : context.gaya.garis.withValues(alpha: 0.15),
                            warnaTeks: wajib ? warnaHitam : context.gaya.redup,
                          ),
                  ),
                  if (!lunas && wajib)
                    IconButton(tooltip: 'Tagih ${anggota.nama} via WhatsApp', onPressed: onTagih, icon: const Icon(Icons.chat_outlined))
                  else
                    const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
