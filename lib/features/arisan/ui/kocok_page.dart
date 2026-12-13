// Kocok arisan ala undian: roda berputar, melambat, lalu berhenti di pemenang.
// Hasilnya bisa dibagikan ke grup WA sebagai gambar.
//
// Kalau grup online aktif, kocokan disiarkan live: anggota yang membuka Kaskuy
// melihat roda yang sama berputar di HP masing-masing (TontonKocokPage).

import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/bagikan.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/avatar_anggota.dart';
import '../../gabung/data/gabung_repository.dart';
import '../../grup_online/data/grup_online_repository.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../../tagih/domain/pesan_tagih.dart';
import '../data/arisan_repository.dart';
import '../domain/arisan.dart';
import '../domain/kocok_live.dart';

/// Warna irisan roda, bergantian.
const _warnaIrisan = [warnaLime, warnaUngu, warnaOranye, warnaLangit, warnaKuning, warnaPink];

/// Sudut (radian) jarum penunjuk: tepat di atas.
const _sudutJarum = -pi / 2;

/// Ubah daftar nomor arisan jadi irisan roda (id = urutan).
List<PesertaRoda> pesertaDari(List<NomorArisan> nomor) => [
  for (final (i, n) in nomor.indexed)
    PesertaRoda(
      id: i,
      nama: n.nama,
      warna: n.anggota.first.warna,
      avatar: n.anggota.first.avatar,
      anggota: [for (final a in n.anggota) a.id],
    ),
];

/// Animasi putar roda + konfeti, dipakai layar bendahara dan layar tonton anggota.
mixin _PutarRoda<T extends ConsumerStatefulWidget> on ConsumerState<T>, TickerProviderStateMixin<T> {
  late final AnimationController putar = AnimationController(vsync: this, duration: durasiPutar);
  late final AnimationController konfeti = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  double _awal = 0;
  double _akhir = 0;
  int _irisanTerakhir = -1;

  List<PesertaRoda> get pesertaRoda;
  double get sapuan => 2 * pi / pesertaRoda.length;
  double get sudut => _awal + (_akhir - _awal) * Curves.easeOutQuart.transform(putar.value);
  bool get berputar => putar.isAnimating;

  /// Dipanggil saat roda berhenti.
  void selesaiPutar();

  void siapkanRoda() {
    putar
      ..addListener(() {
        final i = ((((-sudut) % (2 * pi)) + 2 * pi) % (2 * pi) / sapuan).floor();
        if (i != _irisanTerakhir) {
          _irisanTerakhir = i;
          HapticFeedback.selectionClick();
        }
        setState(() {});
      })
      ..addStatusListener((s) {
        if (s != AnimationStatus.completed) return;
        HapticFeedback.heavyImpact();
        selesaiPutar();
        konfeti.forward(from: 0);
      });
  }

  void bersihkanRoda() {
    putar.dispose();
    konfeti.dispose();
  }

  /// Putar roda sampai irisan [indeks] berhenti di jarum. [dari] 0..1 untuk
  /// menyusul putaran yang sudah berjalan (anggota yang telat bergabung).
  void putarKe(int indeks, double geser, {double dari = 0}) {
    final kini = sudut % (2 * pi);
    final tujuan = sudutAkhir(indeks, pesertaRoda.length, geser);
    final selisih = ((tujuan - kini) % (2 * pi) + 2 * pi) % (2 * pi);
    konfeti.reset();
    setState(() {
      _awal = kini;
      _akhir = kini + 2 * pi * 6 + selisih;
    });
    if (dari >= 1) {
      putar.value = 1;
      selesaiPutar();
      return;
    }
    HapticFeedback.mediumImpact();
    putar.forward(from: dari.clamp(0, 1));
  }

  Widget lapisanKonfeti() => Positioned.fill(
    child: IgnorePointer(
      child: AnimatedBuilder(
        animation: konfeti,
        builder: (_, _) => konfeti.isDismissed || konfeti.isCompleted
            ? const SizedBox.shrink()
            : CustomPaint(painter: _LukisKonfeti(konfeti.value)),
      ),
    ),
  );

  Widget roda({required PesertaRoda? pemenang, VoidCallback? onTekan, String? labelTengah}) => LayoutBuilder(
    builder: (context, c) {
      final tinggi = MediaQuery.sizeOf(context).height;
      final ukuran = min(c.maxWidth, max(220.0, tinggi * (pemenang == null ? 0.48 : 0.34)));
      return Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
          width: ukuran,
          height: ukuran,
          child: _Roda(
            peserta: pesertaRoda,
            sudut: sudut,
            progres: putar.value,
            berputar: berputar,
            pemenang: pemenang,
            onTekan: onTekan,
            labelTengah: labelTengah,
          ),
        ),
      );
    },
  );
}

/// Bagikan kartu pemenang (gambar) + teks pengumuman.
Future<void> _bagikanKartu(BuildContext context, GlobalKey kunci, String teks, String nama) async {
  try {
    final batas = kunci.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    final gambar = await batas?.toImage(pixelRatio: 3);
    final data = await gambar?.toByteData(format: ui.ImageByteFormat.png);
    if (!context.mounted) return;
    await bagikan(
      context,
      teks: teks,
      berkas: data == null ? const [] : [XFile.fromData(data.buffer.asUint8List(), mimeType: 'image/png', name: nama)],
      namaBerkas: [nama],
    );
  } catch (_) {
    if (context.mounted) await bagikan(context, teks: teks);
  }
}

Widget _kartuMuncul({required GlobalKey kunci, required Widget kartu}) => TweenAnimationBuilder<double>(
  tween: Tween(begin: 0.6, end: 1),
  duration: const Duration(milliseconds: 700),
  curve: Curves.elasticOut,
  builder: (_, s, child) => Transform.scale(scale: s, child: child),
  child: RepaintBoundary(key: kunci, child: kartu),
);

class _ChipLive extends StatelessWidget {
  const _ChipLive(this.teks);
  final String teks;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFE5484D),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: warnaHitam, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(teks, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Layar bendahara
// ---------------------------------------------------------------------------

class KocokPage extends ConsumerStatefulWidget {
  const KocokPage({super.key, required this.peserta, required this.putaran, required this.nominal});

  final List<NomorArisan> peserta;
  final int putaran;
  final int nominal;

  @override
  ConsumerState<KocokPage> createState() => _KocokPageState();
}

class _KocokPageState extends ConsumerState<KocokPage> with TickerProviderStateMixin, _PutarRoda<KocokPage> {
  final _kunciKartu = GlobalKey();
  late final List<PesertaRoda> _peserta = pesertaDari(widget.peserta);
  late final GrupOnlineRepository _online = ref.read(grupOnlineRepositoryProvider);
  PesertaRoda? _hasil;
  PesertaRoda? _pemenang;
  bool _menyimpan = false;
  bool _membagikan = false;
  bool _disimpan = false;

  /// Siaran live (null kalau grup online tidak aktif).
  KocokLive? _live;
  Timer? _hitungMundur;
  int? _sisaDetik;

  @override
  List<PesertaRoda> get pesertaRoda => _peserta;

  @override
  void initState() {
    super.initState();
    siapkanRoda();
    _mulaiLive();
  }

  Future<void> _mulaiLive() async {
    if (await _online.kode() == null) return;
    final live = KocokLive(
      sesi: Random().nextInt(1 << 30),
      ronde: 0,
      status: StatusLive.tunggu,
      putaran: widget.putaran,
      nominal: widget.nominal,
      peserta: _peserta,
      dibuat: _online.jamServer(),
    );
    try {
      await _online.siarkanLive(live);
      if (mounted) setState(() => _live = live);
    } catch (_) {
      // Gagal online: kocok tetap jalan di HP ini saja.
    }
  }

  void _siarkan(KocokLive live) {
    _live = live;
    _online.siarkanLive(live).then((_) {}, onError: (_) {});
  }

  @override
  void dispose() {
    _hitungMundur?.cancel();
    final live = _live;
    if (live != null && !_disimpan) _siarkan(live.salin(status: StatusLive.batal));
    bersihkanRoda();
    super.dispose();
  }

  @override
  void selesaiPutar() => setState(() => _pemenang = _hasil);

  void _mulai() {
    if (berputar || _sisaDetik != null) return;
    final acak = ref.read(acakProvider);
    final hasil = kocok(_peserta, acak);
    final indeks = _peserta.indexOf(hasil);
    final geser = acak.nextDouble() - 0.5;
    setState(() {
      _hasil = hasil;
      _pemenang = null;
    });
    final live = _live;
    if (live == null) {
      putarKe(indeks, geser);
      return;
    }
    // Live: kasih hitung mundur supaya HP anggota sempat menerima siarannya.
    final mulai = _online.jamServer().add(jedaMulai);
    _siarkan(
      live.salin(status: StatusLive.putar, ronde: live.ronde + 1, mulai: mulai, pemenangId: hasil.id, geser: geser),
    );
    void detik() {
      final sisa = mulai.difference(_online.jamServer());
      if (sisa <= Duration.zero) {
        _hitungMundur?.cancel();
        setState(() => _sisaDetik = null);
        putarKe(indeks, geser);
      } else {
        setState(() => _sisaDetik = (sisa.inMilliseconds / 1000).ceil());
      }
    }

    _hitungMundur?.cancel();
    _hitungMundur = Timer.periodic(const Duration(milliseconds: 100), (_) => detik());
    detik();
  }

  String _pesan(String grup) {
    final p = _pemenang!;
    return pesanPemenang(
      grup: grup,
      pemenang: p.nama,
      putaran: widget.putaran,
      nominal: widget.nominal,
      sisa: [for (final a in _peserta) if (a.id != p.id) a.nama],
    );
  }

  Future<void> _bagikan(String grup) async {
    if (_membagikan) return;
    setState(() => _membagikan = true);
    await _bagikanKartu(context, _kunciKartu, _pesan(grup), 'arisan-putaran-${widget.putaran}.png');
    if (mounted) setState(() => _membagikan = false);
  }

  Future<void> _ajakNonton(String grup) async {
    final pesan =
        'Kocok arisan *$grup* putaran ${widget.putaran} LIVE sekarang! 🎡\n'
        'Buka aplikasi Kaskuy buat nonton rodanya muter bareng-bareng.';
    final bisa = await launchUrl(tautanWhatsApp(pesan), mode: LaunchMode.externalApplication);
    if (!bisa) await Clipboard.setData(ClipboardData(text: pesan));
  }

  Future<void> _simpan() async {
    final p = _pemenang!;
    setState(() => _menyimpan = true);
    // Nomor patungan: uangnya dibagi rata ke pemilik nomor.
    for (final id in p.anggota) {
      await ref
          .read(arisanRepositoryProvider)
          .simpanPemenang(
            anggotaId: id,
            putaran: widget.putaran,
            nominal: widget.nominal ~/ p.anggota.length,
            tanggal: ref.read(jamProvider)(),
          );
    }
    _disimpan = true;
    final live = _live;
    if (live != null) _siarkan(live.salin(status: StatusLive.selesai));
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final grup = ref.watch(grupProvider).value?.nama ?? '';
    final teks = Theme.of(context).textTheme;
    final pemenang = _pemenang;
    final bawah = MediaQuery.paddingOf(context).bottom;
    final sibuk = berputar || _sisaDetik != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Kocok arisan')),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + bawah),
            children: [
              if (_live != null) ...[const _ChipLive('LIVE · ANGGOTA BISA NONTON'), const SizedBox(height: 8)],
              Text(
                pemenang == null ? 'Siapa yang beruntung?' : 'Ada pemenangnya!',
                textAlign: TextAlign.center,
                style: teks.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Putaran ${widget.putaran} · ${_peserta.length} peserta · ${rupiah(widget.nominal)}',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.gaya.redup, fontSize: 13),
              ),
              const SizedBox(height: 16),
              roda(pemenang: pemenang, onTekan: pemenang == null ? _mulai : null, labelTengah: _sisaDetik?.toString()),
              const SizedBox(height: 20),
              if (pemenang == null) ...[
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: warnaHitam,
                    foregroundColor: warnaLime,
                    minimumSize: const Size.fromHeight(54),
                    textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 17),
                  ),
                  onPressed: sibuk ? null : _mulai,
                  icon: const Icon(Icons.casino_outlined),
                  label: Text(
                    _sisaDetik != null ? 'Siap-siap... $_sisaDetik' : (berputar ? 'Lagi muter...' : 'Putar sekarang!'),
                  ),
                ),
                if (_live != null && !sibuk) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => _ajakNonton(grup),
                    icon: const Icon(Icons.campaign_outlined),
                    label: const Text('Ajak anggota nonton (WA)'),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Anggota yang buka Kaskuy lihat roda yang sama muter di HP masing-masing.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.gaya.redup, fontSize: 12),
                  ),
                ],
              ] else ...[
                _kartuMuncul(
                  kunci: _kunciKartu,
                  kartu: KartuPemenang(
                    grup: grup,
                    pemenang: pemenang,
                    putaran: widget.putaran,
                    nominal: widget.nominal,
                    sisa: _peserta.length - 1,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: warnaHitam,
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: _membagikan ? null : () => _bagikan(grup),
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Bagikan ke grup WA'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _menyimpan ? null : _mulai,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Kocok ulang'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _menyimpan ? null : _simpan,
                        icon: const Icon(Icons.check),
                        label: const Text('Simpan'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          lapisanKonfeti(),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layar anggota: nonton kocokan live
// ---------------------------------------------------------------------------

class TontonKocokPage extends ConsumerStatefulWidget {
  const TontonKocokPage({super.key, required this.kode, required this.live, this.grup = '', this.sayaId});

  final String kode;
  final KocokLive live;
  final String grup;
  final int? sayaId;

  @override
  ConsumerState<TontonKocokPage> createState() => _TontonKocokPageState();
}

class _TontonKocokPageState extends ConsumerState<TontonKocokPage>
    with TickerProviderStateMixin, _PutarRoda<TontonKocokPage> {
  final _kunciKartu = GlobalKey();
  late final GabungRepository _repo = ref.read(gabungRepositoryProvider);
  late KocokLive _live = widget.live;
  Timer? _tanya;
  Timer? _hitungMundur;
  int? _sisaDetik;
  int _rondeDiputar = -1;
  PesertaRoda? _pemenang;
  bool _membagikan = false;
  late final DateTime _dibuka = DateTime.now();

  @override
  List<PesertaRoda> get pesertaRoda => _live.peserta;

  @override
  void initState() {
    super.initState();
    siapkanRoda();
    _terapkan(_live);
    // Tanya server tiap 1,5 detik, hanya selama layar ini terbuka (maks 15 menit).
    _tanya = Timer.periodic(const Duration(milliseconds: 1500), (_) => _cek());
  }

  @override
  void dispose() {
    _tanya?.cancel();
    _hitungMundur?.cancel();
    bersihkanRoda();
    super.dispose();
  }

  Future<void> _cek() async {
    if (DateTime.now().difference(_dibuka) > const Duration(minutes: 15) ||
        _live.status == StatusLive.selesai ||
        _live.status == StatusLive.batal) {
      _tanya?.cancel();
      return;
    }
    try {
      final baru = await _repo.ambilLive(widget.kode);
      if (!mounted || baru == null || baru.sesi != _live.sesi) return;
      _terapkan(baru);
    } catch (_) {}
  }

  @override
  void selesaiPutar() => setState(() => _pemenang = _live.pemenang);

  void _terapkan(KocokLive live) {
    setState(() => _live = live);
    final mulai = live.mulai;
    if (live.ronde == _rondeDiputar || mulai == null || live.indeksPemenang < 0) return;
    if (live.status != StatusLive.putar && live.status != StatusLive.selesai) return;
    _rondeDiputar = live.ronde;
    setState(() => _pemenang = null);
    void detik() {
      final sisa = mulai.difference(_repo.jamServer());
      if (sisa <= Duration.zero) {
        _hitungMundur?.cancel();
        setState(() => _sisaDetik = null);
        final telat = -sisa.inMilliseconds / durasiPutar.inMilliseconds;
        putarKe(live.indeksPemenang, live.geser, dari: telat);
      } else {
        setState(() => _sisaDetik = (sisa.inMilliseconds / 1000).ceil());
      }
    }

    _hitungMundur?.cancel();
    _hitungMundur = Timer.periodic(const Duration(milliseconds: 100), (_) => detik());
    detik();
  }

  String get _keterangan => switch (_live.status) {
    _ when _sisaDetik != null => 'Roda mulai muter dalam $_sisaDetik...',
    _ when berputar => 'Muter... siapa ya?',
    StatusLive.tunggu => 'Nunggu bendahara pencet PUTAR...',
    StatusLive.batal => 'Kocokan dibatalkan bendahara.',
    StatusLive.selesai => 'Hasilnya sudah disimpan bendahara.',
    StatusLive.putar => 'Ini hasilnya! Bendahara bisa kocok ulang atau simpan.',
  };

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final pemenang = _pemenang;
    final bawah = MediaQuery.paddingOf(context).bottom;
    final sayaMenang = pemenang != null && pemenang.anggota.contains(widget.sayaId);

    return Scaffold(
      appBar: AppBar(title: const Text('Nonton kocok arisan')),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + bawah),
            children: [
              if (_live.status == StatusLive.tunggu || _live.status == StatusLive.putar) ...[
                const _ChipLive('LIVE'),
                const SizedBox(height: 8),
              ],
              Text(
                pemenang == null ? 'Siapa yang beruntung?' : (sayaMenang ? 'Kamu menang!' : 'Ada pemenangnya!'),
                textAlign: TextAlign.center,
                style: teks.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Putaran ${_live.putaran} · ${_live.peserta.length} peserta · ${rupiah(_live.nominal)}',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.gaya.redup, fontSize: 13),
              ),
              const SizedBox(height: 16),
              roda(pemenang: pemenang, labelTengah: _sisaDetik?.toString() ?? (pemenang == null ? '?' : null)),
              const SizedBox(height: 16),
              Text(_keterangan, textAlign: TextAlign.center, style: teks.titleMedium),
              if (pemenang != null) ...[
                const SizedBox(height: 16),
                _kartuMuncul(
                  kunci: _kunciKartu,
                  kartu: KartuPemenang(
                    grup: widget.grup,
                    pemenang: pemenang,
                    putaran: _live.putaran,
                    nominal: _live.nominal,
                    sisa: _live.peserta.length - 1,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _membagikan
                      ? null
                      : () async {
                          setState(() => _membagikan = true);
                          await _bagikanKartu(
                            context,
                            _kunciKartu,
                            pesanPemenang(
                              grup: widget.grup,
                              pemenang: pemenang.nama,
                              putaran: _live.putaran,
                              nominal: _live.nominal,
                              sisa: [for (final a in _live.peserta) if (a.id != pemenang.id) a.nama],
                            ),
                            'arisan-putaran-${_live.putaran}.png',
                          );
                          if (mounted) setState(() => _membagikan = false);
                        },
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Bagikan kartunya'),
                ),
              ],
            ],
          ),
          lapisanKonfeti(),
        ],
      ),
    );
  }
}

/// Roda undian dengan jarum di atas dan tombol PUTAR di tengah.
class _Roda extends StatelessWidget {
  const _Roda({
    required this.peserta,
    required this.sudut,
    required this.progres,
    required this.berputar,
    required this.pemenang,
    required this.onTekan,
    this.labelTengah,
  });

  final List<PesertaRoda> peserta;
  final double sudut;
  final double progres;
  final bool berputar;
  final PesertaRoda? pemenang;
  final VoidCallback? onTekan;
  final String? labelTengah;

  @override
  Widget build(BuildContext context) {
    final n = peserta.length;
    final sapuan = 2 * pi / n;
    return LayoutBuilder(
      builder: (context, c) {
        final s = c.maxWidth;
        final jari = s / 2;
        final ukAvatar = n > 14 ? 0.0 : min(34.0, jari * sapuan * 0.42).clamp(20.0, 34.0);
        final fonta = n > 20 ? 10.0 : (n > 12 ? 12.0 : 14.0);
        // Jarum bergoyang sedikit tiap melewati batas irisan.
        final dalamIrisan = (((-sudut) % sapuan) + sapuan) % sapuan / sapuan;
        final goyang = berputar ? -0.35 * max(0.0, 1 - dalamIrisan / 0.3) : 0.0;
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Bayangan tebal ala neo-brutalist.
            Positioned(
              left: 6,
              top: 6,
              width: s,
              height: s,
              child: const DecoratedBox(decoration: BoxDecoration(color: warnaHitam, shape: BoxShape.circle)),
            ),
            Transform.rotate(
              angle: sudut,
              child: SizedBox(
                width: s,
                height: s,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _LukisRoda(n: n, pemenang: pemenang == null ? null : peserta.indexWhere((p) => p.id == pemenang!.id)),
                      ),
                    ),
                    for (final (i, a) in peserta.indexed)
                      Positioned.fill(
                        child: Transform.rotate(
                          angle: _sudutJarum + (i + 0.5) * sapuan,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: EdgeInsets.only(right: jari * 0.1),
                              child: SizedBox(
                                width: jari * 0.62,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        a.nama,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          color: warnaHitam,
                                          fontWeight: FontWeight.w700,
                                          fontSize: fonta,
                                        ),
                                      ),
                                    ),
                                    if (ukAvatar > 0) ...[
                                      const SizedBox(width: 6),
                                      Transform.rotate(
                                        angle: pi / 2,
                                        child: AvatarAnggota(
                                          nama: a.nama,
                                          warna: Color(a.warna),
                                          avatar: a.avatar,
                                          ukuran: ukAvatar,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Lampu di pinggir roda, berkedip saat berputar.
            Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _LukisLampu(progres, berputar)))),
            // Tombol tengah.
            Material(
              color: warnaHitam,
              shape: const CircleBorder(side: BorderSide(color: Colors.white, width: 3)),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTekan,
                child: SizedBox(
                  width: s * 0.24,
                  height: s * 0.24,
                  child: Center(
                    child: FittedBox(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          labelTengah ?? (pemenang == null ? 'PUTAR' : 'YAY!'),
                          style: const TextStyle(color: warnaLime, fontWeight: FontWeight.w800, fontSize: 18),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Jarum.
            Positioned(
              top: -14,
              child: Transform.rotate(
                angle: goyang,
                alignment: Alignment.topCenter,
                child: CustomPaint(size: Size(s * 0.11, s * 0.14), painter: const _LukisJarum()),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LukisRoda extends CustomPainter {
  const _LukisRoda({required this.n, required this.pemenang});

  final int n;
  final int? pemenang;

  @override
  void paint(Canvas canvas, Size size) {
    final pusat = size.center(Offset.zero);
    final r = size.width / 2;
    final kotak = Rect.fromCircle(center: pusat, radius: r);
    final sapuan = 2 * pi / n;
    final garis = Paint()
      ..color = warnaHitam
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    for (var i = 0; i < n; i++) {
      var warna = _warnaIrisan[i % _warnaIrisan.length];
      // Irisan terakhir jangan sama warnanya dengan irisan pertama.
      if (i == n - 1 && n > 1 && i % _warnaIrisan.length == 0) warna = _warnaIrisan[2];
      if (pemenang != null && i != pemenang) warna = Color.lerp(warna, Colors.white, 0.55)!;
      final mulai = _sudutJarum + i * sapuan;
      canvas.drawArc(kotak, mulai, sapuan, true, Paint()..color = warna);
      if (n > 1) canvas.drawArc(kotak, mulai, sapuan, true, garis);
    }
    canvas.drawCircle(pusat, r - 2, garis..strokeWidth = 5);
  }

  @override
  bool shouldRepaint(_LukisRoda old) => old.n != n || old.pemenang != pemenang;
}

class _LukisLampu extends CustomPainter {
  const _LukisLampu(this.progres, this.berputar);

  final double progres;
  final bool berputar;

  @override
  void paint(Canvas canvas, Size size) {
    final pusat = size.center(Offset.zero);
    final r = size.width / 2 - 11;
    const jumlah = 18;
    final fase = (progres * 40).floor();
    for (var i = 0; i < jumlah; i++) {
      final a = 2 * pi * i / jumlah;
      final titik = pusat + Offset(cos(a), sin(a)) * r;
      final nyala = !berputar || (i + fase).isEven;
      canvas.drawCircle(titik, 5.5, Paint()..color = warnaHitam);
      canvas.drawCircle(titik, 3.5, Paint()..color = nyala ? Colors.white : warnaOranye);
    }
  }

  @override
  bool shouldRepaint(_LukisLampu old) => old.progres != progres || old.berputar != berputar;
}

class _LukisJarum extends CustomPainter {
  const _LukisJarum();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final jalur = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w / 2, h)
      ..close();
    canvas.drawPath(jalur.shift(const Offset(3, 3)), Paint()..color = warnaHitam);
    canvas.drawPath(jalur, Paint()..color = warnaOranye);
    canvas.drawPath(
      jalur,
      Paint()
        ..color = warnaHitam
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_LukisJarum old) => false;
}

/// Hujan konfeti setelah pemenang keluar.
class _LukisKonfeti extends CustomPainter {
  _LukisKonfeti(this.t);

  final double t;
  static final _acak = Random(42);
  static final _potongan = List.generate(
    90,
    (_) => (
      x: _acak.nextDouble(),
      tunda: _acak.nextDouble() * 0.35,
      cepat: 0.8 + _acak.nextDouble() * 0.7,
      ayun: _acak.nextDouble() * 2 * pi,
      warna: [warnaLime, warnaUngu, warnaOranye, warnaPink, warnaLangit, warnaKuning][_acak.nextInt(6)],
      lebar: 6 + _acak.nextDouble() * 6,
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _potongan) {
      final u = ((t - p.tunda) / (1 - p.tunda)).clamp(0.0, 1.0);
      if (u <= 0) continue;
      final y = -20 + (size.height + 40) * u * p.cepat;
      final x = p.x * size.width + sin(p.ayun + u * 10) * 18;
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(p.ayun + u * 12);
      final kotak = Rect.fromCenter(center: Offset.zero, width: p.lebar, height: p.lebar * 0.55);
      canvas
        ..drawRect(kotak, Paint()..color = p.warna.withValues(alpha: 1 - max(0, u - 0.8) * 5))
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_LukisKonfeti old) => old.t != t;
}

/// Kartu pemenang yang dibagikan sebagai gambar ke grup WA.
class KartuPemenang extends StatelessWidget {
  const KartuPemenang({
    super.key,
    required this.grup,
    required this.pemenang,
    required this.putaran,
    required this.nominal,
    required this.sisa,
  });

  final String grup;
  final PesertaRoda pemenang;
  final int putaran;
  final int nominal;
  final int sisa;

  @override
  Widget build(BuildContext context) {
    const hitam = TextStyle(color: warnaHitam);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: BoxDecoration(
        color: warnaLime,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: warnaHitam, width: 2.5),
        boxShadow: const [BoxShadow(color: warnaHitam, offset: Offset(5, 5))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: warnaHitam, borderRadius: BorderRadius.circular(99)),
                child: Text(
                  'ARISAN · PUTARAN $putaran',
                  style: const TextStyle(color: warnaLime, fontWeight: FontWeight.w700, fontSize: 11),
                ),
              ),
              const Spacer(),
              const Icon(Icons.celebration, color: warnaHitam, size: 24),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: warnaHitam, width: 2.5),
                  color: Colors.white,
                ),
                padding: const EdgeInsets.all(3),
                child: AvatarAnggota(
                  nama: pemenang.nama,
                  warna: Color(pemenang.warna),
                  avatar: pemenang.avatar,
                  ukuran: 72,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat!',
                      style: hitam.copyWith(fontFamily: 'SpaceGrotesk', fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        pemenang.nama,
                        style: hitam.copyWith(fontFamily: 'SpaceGrotesk', fontWeight: FontWeight.w700, fontSize: 30),
                      ),
                    ),
                    Text('dapat ${rupiah(nominal)}', style: hitam.copyWith(fontWeight: FontWeight.w600, fontSize: 16)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: warnaHitam, thickness: 1.5, height: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  grup.isEmpty ? 'Sisa $sisa orang lagi' : '$grup · sisa $sisa orang lagi',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: hitam.copyWith(fontSize: 12),
                ),
              ),
              Text('dikocok adil di Kaskuy', style: hitam.copyWith(fontSize: 11, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}
