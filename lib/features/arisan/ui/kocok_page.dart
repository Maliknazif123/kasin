// Kocok arisan ala undian: roda berputar, melambat, lalu berhenti di pemenang.
// Hasilnya bisa dibagikan ke grup WA sebagai gambar.

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/avatar_anggota.dart';
import '../../pengaturan/data/pengaturan_repository.dart';
import '../data/arisan_repository.dart';
import '../domain/arisan.dart';

/// Warna irisan roda, bergantian.
const _warnaIrisan = [warnaLime, warnaUngu, warnaOranye, warnaLangit, warnaKuning, warnaPink];

/// Sudut (radian) jarum penunjuk: tepat di atas.
const _sudutJarum = -pi / 2;

class KocokPage extends ConsumerStatefulWidget {
  const KocokPage({super.key, required this.peserta, required this.putaran, required this.nominal});

  final List<AnggotaData> peserta;
  final int putaran;
  final int nominal;

  @override
  ConsumerState<KocokPage> createState() => _KocokPageState();
}

class _KocokPageState extends ConsumerState<KocokPage> with TickerProviderStateMixin {
  late final AnimationController _putar = AnimationController(vsync: this, duration: const Duration(milliseconds: 4600));
  late final AnimationController _konfeti = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  final _kunciKartu = GlobalKey();
  double _awal = 0;
  double _akhir = 0;
  int _irisanTerakhir = -1;
  AnggotaData? _pemenang;
  bool _menyimpan = false;
  bool _membagikan = false;

  double get _sapuan => 2 * pi / widget.peserta.length;
  double get _sudut => _awal + (_akhir - _awal) * Curves.easeOutQuart.transform(_putar.value);
  bool get _berputar => _putar.isAnimating;

  @override
  void initState() {
    super.initState();
    _putar
      ..addListener(_saatBerputar)
      ..addStatusListener((s) {
        if (s != AnimationStatus.completed) return;
        HapticFeedback.heavyImpact();
        setState(() => _pemenang = _hasil);
        _konfeti.forward(from: 0);
      });
  }

  AnggotaData? _hasil;

  @override
  void dispose() {
    _putar.dispose();
    _konfeti.dispose();
    super.dispose();
  }

  /// Irisan yang sedang ada di bawah jarum.
  int _irisanDiJarum(double sudut) {
    final n = widget.peserta.length;
    final relatif = ((-sudut) % (2 * pi) + 2 * pi) % (2 * pi);
    return (relatif / _sapuan).floor() % n;
  }

  void _saatBerputar() {
    final i = _irisanDiJarum(_sudut);
    if (i != _irisanTerakhir) {
      _irisanTerakhir = i;
      HapticFeedback.selectionClick();
    }
    setState(() {});
  }

  void _mulai() {
    if (_berputar) return;
    final acak = ref.read(acakProvider);
    final hasil = kocok(widget.peserta, acak);
    final i = widget.peserta.indexOf(hasil);
    // Irisan i ada di tengah jarum saat sudut putar = -(i + 0.5) * sapuan.
    final tujuan = -(i + 0.5) * _sapuan + (acak.nextDouble() - 0.5) * _sapuan * 0.6;
    final kini = _sudut % (2 * pi);
    final selisih = ((tujuan - kini) % (2 * pi) + 2 * pi) % (2 * pi);
    setState(() {
      _hasil = hasil;
      _pemenang = null;
      _awal = kini;
      _akhir = kini + 2 * pi * 6 + selisih;
    });
    _konfeti.reset();
    HapticFeedback.mediumImpact();
    _putar.forward(from: 0);
  }

  String _pesan(String grup) {
    final p = _pemenang!;
    return pesanPemenang(
      grup: grup,
      pemenang: p.nama,
      putaran: widget.putaran,
      nominal: widget.nominal,
      sisa: [for (final a in widget.peserta) if (a.id != p.id) a.nama],
    );
  }

  Future<void> _bagikan(String grup) async {
    if (_membagikan) return;
    setState(() => _membagikan = true);
    final teks = _pesan(grup);
    try {
      final batas = _kunciKartu.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      final gambar = await batas?.toImage(pixelRatio: 3);
      final data = await gambar?.toByteData(format: ui.ImageByteFormat.png);
      final nama = 'arisan-putaran-${widget.putaran}.png';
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

  Future<void> _simpan() async {
    final p = _pemenang!;
    setState(() => _menyimpan = true);
    await ref
        .read(arisanRepositoryProvider)
        .simpanPemenang(anggotaId: p.id, putaran: widget.putaran, nominal: widget.nominal, tanggal: ref.read(jamProvider)());
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final grup = ref.watch(grupProvider).value?.nama ?? '';
    final teks = Theme.of(context).textTheme;
    final pemenang = _pemenang;
    final bawah = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(title: const Text('Kocok arisan')),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + bawah),
            children: [
              Text(
                pemenang == null ? 'Siapa yang beruntung?' : 'Ada pemenangnya!',
                textAlign: TextAlign.center,
                style: teks.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Putaran ${widget.putaran} · ${widget.peserta.length} peserta · ${rupiah(widget.nominal)}',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.gaya.redup, fontSize: 13),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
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
                        peserta: widget.peserta,
                        sudut: _sudut,
                        progres: _putar.value,
                        berputar: _berputar,
                        pemenang: pemenang,
                        onTekan: pemenang == null ? _mulai : null,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              if (pemenang == null)
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: warnaHitam,
                    foregroundColor: warnaLime,
                    minimumSize: const Size.fromHeight(54),
                    textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 17),
                  ),
                  onPressed: _berputar ? null : _mulai,
                  icon: const Icon(Icons.casino_outlined),
                  label: Text(_berputar ? 'Lagi muter...' : 'Putar sekarang!'),
                )
              else ...[
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.6, end: 1),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.elasticOut,
                  builder: (_, s, child) => Transform.scale(scale: s, child: child),
                  child: RepaintBoundary(
                    key: _kunciKartu,
                    child: KartuPemenang(
                      grup: grup,
                      pemenang: pemenang,
                      putaran: widget.putaran,
                      nominal: widget.nominal,
                      sisa: widget.peserta.length - 1,
                    ),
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
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _konfeti,
                builder: (_, _) => _konfeti.isDismissed || _konfeti.isCompleted
                    ? const SizedBox.shrink()
                    : CustomPaint(painter: _LukisKonfeti(_konfeti.value)),
              ),
            ),
          ),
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
  });

  final List<AnggotaData> peserta;
  final double sudut;
  final double progres;
  final bool berputar;
  final AnggotaData? pemenang;
  final VoidCallback? onTekan;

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
                        painter: _LukisRoda(n: n, pemenang: pemenang == null ? null : peserta.indexOf(pemenang!)),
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
                          pemenang == null ? 'PUTAR' : 'YAY!',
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
  final AnggotaData pemenang;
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
              Text('dikocok adil di KASIN', style: hitam.copyWith(fontSize: 11, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}
