// Tutorial singkat "cara pakai Kaskuy": muncul sekali saat pertama buka,
// dan bisa dibuka lagi dari menu Lainnya atau tab Saya.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/kartu_tebal.dart';
import '../../avatar/domain/avatar.dart';
import '../../pengaturan/data/pengaturan_repository.dart';

/// Kunci pengaturan: sudah pernah melihat tutorial.
const kunciTutorial = 'tutorial_dilihat';

Future<void> bukaCaraPakai(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CaraPakaiPage()));

/// Isi satu halaman tutorial.
class LangkahTutorial {
  const LangkahTutorial(this.label, this.judul, this.isi, this.warna, this.gambar);
  final String label;
  final String judul;
  final String isi;
  final Color warna;
  final Widget Function(BuildContext) gambar;
}

final langkahTutorial = <LangkahTutorial>[
  LangkahTutorial(
    'Halo!',
    'Kas grup tanpa drama',
    'Kaskuy bantu bendahara nyatat iuran dan pengeluaran, '
        'dan bikin semua anggota bisa lihat uangnya ke mana. Yuk lihat cara pakainya, cuma 1 menit.',
    warnaLime,
    (_) => const _Kerumunan(),
  ),
  LangkahTutorial(
    'Bendahara · 1',
    'Tandai lunas sekali ketuk',
    'Di tab Anggota, ketuk nama yang sudah bayar. Yang belum bayar bisa langsung ditagih lewat WhatsApp.',
    warnaUngu,
    (_) => const _DaftarLunas(),
  ),
  LangkahTutorial(
    'Bendahara · 2',
    'Undang anggota lewat WhatsApp',
    'Buka Lainnya, lalu Grup online & undangan. Tekan "Kirim undangan ke WhatsApp". '
        'Anggota tinggal buka link-nya.',
    warnaLangit,
    (_) => const _Undangan(),
  ),
  LangkahTutorial(
    'Anggota',
    'Gabung, pilih nama, rakit avatar',
    'Install Kaskuy, buka link undangan (atau tempel kodenya), pilih namamu, '
        'lalu rakit avatar sesukamu: kacamata, headphone, kamera, dan lainnya.',
    warnaPink,
    (_) => const _Rakit(),
  ),
  LangkahTutorial(
    'Anggota → Bendahara',
    '"Aku sudah bayar"',
    'Habis transfer, anggota tekan "Aku sudah bayar" dan lampirkan foto bukti. '
        'Bendahara cukup tekan Terima, iurannya langsung tercatat lunas.',
    warnaOranye,
    (_) => const _Konfirmasi(),
  ),
  LangkahTutorial(
    'Arisan',
    'Arisan? Kocok bareng, live!',
    'Ketuk nama grup di atas, lalu "Bikin grup arisan". Catat setoran, ikut dobel atau patungan setengah, '
        'terus kocok: roda di HP semua anggota muter bareng, hasilnya sama.',
    warnaLangit,
    (_) => const _ArisanLive(),
  ),
  LangkahTutorial(
    'Semua',
    'Transparan & seru',
    'Semua anggota bisa lihat saldo dan uang kas dipakai buat apa. '
        'Tiap akhir bulan ada Kas Wrapped yang siap dibagikan.',
    warnaKuning,
    (_) => const _Transparan(),
  ),
];

class CaraPakaiPage extends ConsumerStatefulWidget {
  const CaraPakaiPage({super.key});

  @override
  ConsumerState<CaraPakaiPage> createState() => _CaraPakaiPageState();
}

class _CaraPakaiPageState extends ConsumerState<CaraPakaiPage> {
  final _halaman = PageController();
  int _ke = 0;

  @override
  void dispose() {
    _halaman.dispose();
    super.dispose();
  }

  Future<void> _selesai() async {
    await ref.read(pengaturanIndukProvider).simpan(kunciTutorial, '1');
    if (mounted) Navigator.of(context).maybePop();
  }

  void _lanjut() {
    if (_ke == langkahTutorial.length - 1) {
      _selesai();
    } else {
      _halaman.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final akhir = _ke == langkahTutorial.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Cara pakai Kaskuy',
                        style: teks.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!akhir) TextButton(onPressed: _selesai, child: const Text('Lewati')),
                  ],
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _halaman,
                itemCount: langkahTutorial.length,
                onPageChanged: (i) => setState(() => _ke = i),
                itemBuilder: (context, i) => _Halaman(langkahTutorial[i]),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < langkahTutorial.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _ke ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _ke ? context.gaya.garis : context.gaya.redup.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: _lanjut, child: Text(akhir ? 'Mulai sekarang' : 'Lanjut')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Halaman extends StatelessWidget {
  const _Halaman(this.l);
  final LangkahTutorial l;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight - 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KartuTebal(
                warna: l.warna,
                padding: const EdgeInsets.all(18),
                child: SizedBox(height: 230, child: Center(child: l.gambar(context))),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: l.warna,
                    border: Border.all(color: warnaHitam, width: 2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    l.label,
                    style: const TextStyle(color: warnaHitam, fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(l.judul, style: teks.headlineMedium),
              const SizedBox(height: 8),
              Text(l.isi, style: TextStyle(fontSize: 16, height: 1.45, color: context.gaya.redup)),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Ilustrasi kecil (dibuat dari widget, tanpa file gambar) ----------

Widget _ava(List<int> n, double ukuran) => SvgPicture.string(avatarSvg(Avatar(n)), width: ukuran, height: ukuran);

const _a1 = [0, 4, 3, 0, 1, 1, 0, 1, 1, 0];
const _a2 = [2, 1, 0, 1, 0, 0, 1, 0, 0, 1];
const _a3 = [1, 4, 5, 2, 2, 4, 0, 1, 1, 1];
const _a4 = [3, 3, 1, 4, 3, 3, 1, 3, 2, 0];
const _a5 = [4, 5, 6, 6, 4, 2, 3, 0, 3, 3];

/// Kotak putih bergaris tebal untuk elemen tiruan di ilustrasi.
class _Kotak extends StatelessWidget {
  const _Kotak({required this.child, this.warna = Colors.white, this.padding = const EdgeInsets.all(8)});
  final Widget child;
  final Color warna;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: warna,
      border: Border.all(color: warnaHitam, width: 2),
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [BoxShadow(color: warnaHitam, offset: Offset(3, 3))],
    ),
    child: DefaultTextStyle(
      style: const TextStyle(color: warnaHitam, fontWeight: FontWeight.w700, fontSize: 13, fontFamily: fontTeks),
      child: IconTheme(
        data: const IconThemeData(color: warnaHitam),
        child: child,
      ),
    ),
  );
}

class _Kerumunan extends StatelessWidget {
  const _Kerumunan();

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [_ava(_a1, 74), _ava(_a2, 90), _ava(_a3, 74)]),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [_ava(_a4, 74), _ava(_a5, 74)]),
        const SizedBox(height: 8),
        Image.asset('assets/ikon/logo.png', width: 72, height: 72, semanticLabel: 'Logo Kaskuy'),
      ],
    ),
  );
}

class _DaftarLunas extends StatelessWidget {
  const _DaftarLunas();

  @override
  Widget build(BuildContext context) {
    Widget baris(List<int> a, String nama, bool lunas) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _Kotak(
        padding: const EdgeInsets.fromLTRB(6, 4, 10, 4),
        child: Row(
          children: [
            _ava(a, 36),
            const SizedBox(width: 8),
            Expanded(child: Text(nama)),
            _Kotak(
              warna: lunas ? warnaLime : Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              child: Text(lunas ? 'LUNAS' : 'BELUM', style: const TextStyle(fontSize: 11)),
            ),
          ],
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        baris(_a1, 'Nadia', true),
        baris(_a2, 'Raka', true),
        Stack(
          clipBehavior: Clip.none,
          children: [
            baris(_a4, 'Dimas', false),
            const Positioned(right: 30, bottom: -6, child: Icon(Icons.touch_app, size: 34, color: warnaHitam)),
          ],
        ),
      ],
    );
  }
}

class _Undangan extends StatelessWidget {
  const _Undangan();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _Kotak(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kode grup', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
            Text('k7m2xq9pa4tz', style: TextStyle(fontFamily: fontJudul, fontSize: 20)),
          ],
        ),
      ),
      const SizedBox(height: 12),
      const _Kotak(
        warna: warnaHitam,
        padding: EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.send, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'Kirim undangan ke WhatsApp',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final a in [_a1, _a2, _a3, _a4])
            Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: _ava(a, 44)),
          const Icon(Icons.arrow_back, color: warnaHitam),
        ],
      ),
    ],
  );
}

class _Rakit extends StatelessWidget {
  const _Rakit();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _ava(_a3, 130),
      const SizedBox(width: 12),
      const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Kotak(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4), child: Text('Kacamata')),
          SizedBox(height: 8),
          _Kotak(
            warna: warnaLime,
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text('Headphone'),
          ),
          SizedBox(height: 8),
          _Kotak(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4), child: Text('Kamera')),
          SizedBox(height: 8),
          _Kotak(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4), child: Text('Hijab')),
        ],
      ),
    ],
  );
}

class _Konfirmasi extends StatelessWidget {
  const _Konfirmasi();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Align(
        alignment: Alignment.centerLeft,
        child: _Kotak(
          warna: warnaUngu,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_outline, size: 18),
              SizedBox(width: 6),
              Flexible(child: Text('Aku sudah bayar')),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      _Kotak(
        child: Column(
          children: [
            Row(
              children: [
                _ava(_a5, 38),
                const SizedBox(width: 8),
                const Expanded(child: Text('Salsa · iuran minggu ini')),
                const Text('Rp20.000'),
              ],
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                Expanded(
                  child: _Kotak(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Center(child: Text('Tolak')),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: _Kotak(
                    warna: warnaLime,
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Center(child: Text('Terima ✓')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

class _Transparan extends StatelessWidget {
  const _Transparan();

  @override
  Widget build(BuildContext context) {
    Widget baris(IconData ikon, String judul, String nominal) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(ikon, size: 18),
          const SizedBox(width: 6),
          Expanded(
            child: Text(judul, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Text(nominal),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Kotak(
          warna: warnaUngu,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Saldo kas grup', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
              Text('Rp2.095.000', style: TextStyle(fontFamily: fontJudul, fontSize: 24)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Kotak(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Uang kas dipakai buat apa?'),
              baris(Icons.north_east, 'Fotokopi modul', '−Rp90.000'),
              baris(Icons.north_east, 'Spidol + penghapus', '−Rp35.000'),
            ],
          ),
        ),
      ],
    );
  }
}

class _ArisanLive extends StatelessWidget {
  const _ArisanLive();

  @override
  Widget build(BuildContext context) {
    Widget chip(String t, Color w) => _Kotak(
      warna: w,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Text(t, style: const TextStyle(fontSize: 11)),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        chip('● LIVE', const Color(0xFFFF5A5A)),
        const SizedBox(height: 8),
        SizedBox(
          width: 150,
          height: 160,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: 10,
                child: SizedBox(
                  width: 150,
                  height: 150,
                  child: CustomPaint(
                    painter: _RodaMini(),
                    child: Center(
                      child: Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: warnaHitam,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Text(
                          'YAY!',
                          style: TextStyle(color: warnaLime, fontFamily: fontJudul, fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Icon(Icons.arrow_drop_down, size: 34, color: warnaHitam),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [chip('2 nomor', warnaUngu), const SizedBox(width: 6), chip('½ patungan', warnaKuning)],
        ),
      ],
    );
  }
}

class _RodaMini extends CustomPainter {
  static const _warna = [warnaUngu, warnaOranye, warnaLangit, warnaKuning, warnaPink, Color(0xFFB8F0D8)];

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final pusat = size.center(Offset.zero);
    final kotak = Rect.fromCircle(center: pusat, radius: r - 2);
    const n = 6;
    const sudut = 2 * 3.141592653589793 / n;
    for (var i = 0; i < n; i++) {
      canvas.drawArc(kotak, -1.5708 + i * sudut, sudut, true, Paint()..color = _warna[i]);
      canvas.drawArc(
        kotak,
        -1.5708 + i * sudut,
        sudut,
        true,
        Paint()
          ..color = warnaHitam
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    canvas.drawCircle(
      pusat,
      r - 2,
      Paint()
        ..color = warnaHitam
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
