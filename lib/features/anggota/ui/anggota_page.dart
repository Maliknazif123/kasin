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
import '../../arisan/data/arisan_repository.dart';
import '../../arisan/domain/arisan.dart';
import '../../grup/ui/pilih_grup.dart';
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

  /// Pesan tagihan grup yang sudah diedit, berlaku selama pesan otomatisnya
  /// ([_pesanAsal]) belum berubah (misal ada yang baru lunas).
  String? _pesanEdit;
  String? _pesanAsal;

  Future<void> _editPesan(String otomatis, String sekarang) async {
    final c = TextEditingController(text: sekarang);
    final hasil = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit pesan tagihan'),
        content: SizedBox(
          width: 400,
          child: TextField(
            controller: c,
            autofocus: true,
            minLines: 6,
            maxLines: 12,
            decoration: const InputDecoration(hintText: 'Tulis pesan buat grup'),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, otomatis), child: const Text('Pakai bawaan')),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, c.text), child: const Text('Simpan')),
        ],
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), c.dispose);
    if (hasil == null || !mounted) return;
    setState(() {
      final bawaan = hasil.trim().isEmpty || hasil == otomatis;
      _pesanEdit = bawaan ? null : hasil;
      _pesanAsal = bawaan ? null : otomatis;
    });
  }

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
    final sebelum = ref.read(anggotaProvider).value ?? const <AnggotaData>[];
    await ref.read(anggotaRepositoryProvider).tambah(nama, sejak: kunciPeriode(sekarang, grup.periode));
    _namaBaru.clear();
    if (!mounted) return;
    // Arisan: kalau putaran ini sudah ada yang dapat, tawarkan kabar ke grup WA
    // supaya semua (termasuk anggota baru) tahu nominal baru dan siapa yang sudah dapat.
    final undian = ref.read(grupArisanProvider) ? (ref.read(undianProvider).value ?? const <UndianData>[]) : const <UndianData>[];
    final kunciKini = kunciPeriode(sekarang, grup.periode);
    final aktifSebelum = sebelum.where((a) => aktifPada(a, kunciKini)).toList();
    final putaran = putaranAktif(undian, aktifSebelum);
    final menang = pemenangPutaran(undian, putaran);
    if (menang.isEmpty) {
      _info('$nama ditambahkan');
      return;
    }
    final nama0 = {for (final a in sebelum) a.id: a.nama};
    final jumlah = jumlahNomor(aktifSebelum) + 1;
    final pesan = pesanAnggotaBaruArisan(
      grup: grup.nama,
      nama: nama,
      putaran: putaran,
      jumlahNomor: jumlah,
      nominal: nominalArisan(grup.iuran, jumlah),
      sudahDapat: [for (final u in menang) (nama: nama0[u.anggotaId] ?? '-', nominal: u.nominal)],
    );
    _info(
      '$nama ditambahkan. Kabari grup soal nominal baru?',
      aksi: SnackBarAction(label: 'Kabari WA', onPressed: () => _bukaWa(pesan)),
    );
  }

  static const _kunciAvatar = '\u0000avatar';
  static const _kunciKeluar = '\u0000keluar';

  Future<void> _keluarkan(AnggotaData a, String kunci) async {
    final grup = ref.read(grupProvider).value;
    if (grup == null) return;
    final depan = geserPeriode(kunci, grup.periode, 1);
    final pilih = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${a.nama} keluar dari grup', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              const Text('Riwayat bayarnya tetap ada. Mulai periode yang dipilih, dia tidak ditagih lagi.'),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () => Navigator.pop(context, kunci),
                child: Text('Mulai ${labelPeriode(kunci, grup.periode)}'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, depan),
                child: Text('Mulai ${labelPeriode(depan, grup.periode)}'),
              ),
            ],
          ),
        ),
      ),
    );
    if (pilih == null) return;
    final repo = ref.read(anggotaRepositoryProvider);
    await repo.ubahKeluar(a.id, pilih);
    _info(
      '${a.nama} keluar mulai ${labelPeriode(pilih, grup.periode)}',
      aksi: SnackBarAction(label: 'Batal', onPressed: () => repo.ubahKeluar(a.id, a.keluar)),
    );
  }

  Future<void> _ubahNama(AnggotaData a, String kunci) async {
    final c = TextEditingController(text: a.nama);
    final nomor = TextEditingController(text: a.nomorWa ?? '');
    final arisan = ref.read(grupArisanProvider);
    var bagian = a.bagian;
    final baru = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
        title: const Text('Ubah anggota'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context, _kunciAvatar),
              icon: const Icon(Icons.brush_outlined),
              label: const Text('Ubah avatar'),
            ),
            const SizedBox(height: 12),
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
                helperText: 'Tagih langsung ke chat dia',
              ),
              onSubmitted: (_) => Navigator.pop(context, c.text),
            ),
            if (arisan) ...[
              const SizedBox(height: 14),
              const Text('Ikut arisan berapa nomor?', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 1, label: Text('½')),
                  ButtonSegment(value: 2, label: Text('1')),
                  ButtonSegment(value: 4, label: Text('2')),
                ],
                selected: {bagian},
                showSelectedIcon: false,
                onSelectionChanged: (v) => setDialog(() => bagian = v.first),
              ),
              const SizedBox(height: 4),
              Text(
                switch (bagian) {
                  1 => 'Patungan berdua dengan anggota ½ lainnya, setor setengah.',
                  4 => 'Dobel: dua nomor, setor dua kali lipat.',
                  _ => 'Satu nomor, setoran biasa.',
                },
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, _kunciKeluar),
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Keluar grup'),
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, c.text), child: const Text('Simpan')),
        ],
      ),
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
    if (baru == _kunciKeluar) {
      if (mounted) await _keluarkan(a, kunci);
      return;
    }
    if (baru == null) return;
    if (baru.trim().isNotEmpty) await repo.ubahNama(a.id, baru);
    if (bagian != a.bagian) await repo.ubahBagian(a.id, bagian);
    if (nomorBaru.trim().isNotEmpty && rapikanNomorWa(nomorBaru) == null) {
      _info('Nomor WA kurang tepat, contoh: 081234567890');
      return;
    }
    await repo.ubahNomorWa(a.id, nomorBaru.trim().isEmpty ? null : rapikanNomorWa(nomorBaru));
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
      nominal: iuranAnggota(grup.iuran, a.bagian),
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
    // Yang sudah keluar disembunyikan, kecuali kalau periode ini dia masih bayar.
    final tampil = [for (final a in anggota) if (aktifPada(a, kunci) || sudah.containsKey(a.id)) a];
    final keluar = [for (final a in anggota) if (!tampil.contains(a)) a];
    final pesanOtomatis = pesanGrup(belum: [for (final a in belum) a.nama], grup: grup.nama, iuran: grup.iuran, periode: sebut);
    final diedit = _pesanEdit != null && _pesanAsal == pesanOtomatis;
    final pesanGrupTeks = diedit ? _pesanEdit! : pesanOtomatis;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Text('Iuran $sebut', style: teks.headlineSmall),
            Text(
              '${rupiah(grup.iuran)} per ${ref.watch(grupArisanProvider) ? 'nomor' : 'orang'} · ${tampil.length} anggota',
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
            for (final a in tampil)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _BarisAnggota(
                  anggota: a,
                  bayar: sudah[a.id],
                  wajib: wajibPada(a, kunci),
                  modeAtur: _modeAtur,
                  onTap: () => _toggle(a, grup, kunci, sudah.containsKey(a.id), anggota),
                  onTagih: () => _bukaWa(
                    pesanSatuOrang(nama: a.nama, grup: grup.nama, iuran: iuranAnggota(grup.iuran, a.bagian), periode: sebut),
                    nomor: a.nomorWa,
                  ),
                  onUbah: () => _ubahNama(a, kunci),
                  onHapus: () => _hapus(a),
                ),
              ),
            if (keluar.isNotEmpty)
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 4),
                  title: Text(
                    'Sudah keluar (${keluar.length})',
                    style: TextStyle(fontWeight: FontWeight.w600, color: context.gaya.redup),
                  ),
                  children: [
                    for (final a in keluar)
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                        leading: AvatarAnggota(nama: a.nama, warna: Color(a.warna), avatar: a.avatar),
                        title: Text(a.nama),
                        subtitle: Text('Keluar mulai ${labelPeriode(a.keluar!, grup.periode)}'),
                        trailing: TextButton(
                          onPressed: () async {
                            await ref.read(anggotaRepositoryProvider).ubahKeluar(a.id, null);
                            _info('${a.nama} aktif lagi');
                          },
                          child: const Text('Aktifkan lagi'),
                        ),
                      ),
                  ],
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            diedit ? 'Pesan tagihan buat grup (diedit)' : 'Pesan tagihan buat grup',
                            style: const TextStyle(color: warnaHitam, fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(foregroundColor: warnaHitam, visualDensity: VisualDensity.compact),
                          onPressed: () => _editPesan(pesanOtomatis, pesanGrupTeks),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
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
                            onPressed: () => _bukaWa(pesanGrupTeks),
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
                      Text(
                        switch (anggota.bagian) {
                          1 => '$keterangan · ½ nomor',
                          4 => '$keterangan · 2 nomor',
                          _ => keterangan,
                        },
                        style: TextStyle(fontSize: 12, color: context.gaya.redup),
                      ),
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
