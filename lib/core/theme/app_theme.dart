// Tema warna & bentuk aplikasi untuk mode terang dan gelap.
//
// Gayanya "neo-brutalist bento": kartu membulat dengan garis tebal,
// bayangan kotak tanpa blur, dan warna cerah (lime, ungu muda, oranye).

import 'package:material_ui/material_ui.dart';

const fontTeks = 'Inter';
const fontJudul = 'SpaceGrotesk';

/// Warna khas Kaskuy. Sama di mode terang dan gelap; teks di atasnya selalu hitam.
const warnaLime = Color(0xFFC6F432);
const warnaUngu = Color(0xFFC9B8FF);
const warnaOranye = Color(0xFFFF8A3D);
const warnaPink = Color(0xFFFFD6E8);
const warnaLangit = Color(0xFFBFE9FF);
const warnaKuning = Color(0xFFFFE07A);
const warnaHitam = Color(0xFF111111);

/// Warna avatar anggota, dipakai bergiliran.
const warnaAvatar = [
  warnaPink,
  warnaLangit,
  warnaKuning,
  warnaLime,
  Color(0xFFFFB98A),
  Color(0xFFE3D8FF),
  Color(0xFFB8F5D0),
];

/// Kelengkungan sudut yang dipakai bersama.
const radiusKartu = 22.0;
const radiusInput = 14.0;

/// Gaya tambahan khusus aplikasi ini. Dibaca di widget dengan: context.gaya
class GayaKasin extends ThemeExtension<GayaKasin> {
  const GayaKasin({required this.garis, required this.kartu, required this.belum, required this.redup});

  /// Warna garis tepi & bayangan kartu.
  final Color garis;

  /// Warna dasar kartu putih / abu gelap.
  final Color kartu;

  /// Latar baris anggota yang belum bayar.
  final Color belum;

  /// Teks keterangan yang lebih pudar.
  final Color redup;

  @override
  GayaKasin copyWith({Color? garis, Color? kartu, Color? belum, Color? redup}) => GayaKasin(
    garis: garis ?? this.garis,
    kartu: kartu ?? this.kartu,
    belum: belum ?? this.belum,
    redup: redup ?? this.redup,
  );

  @override
  GayaKasin lerp(GayaKasin? other, double t) => t < 0.5 || other == null ? this : other;
}

extension AmbilGaya on BuildContext {
  GayaKasin get gaya => Theme.of(this).extension<GayaKasin>()!;
  bool get gelap => Theme.of(this).brightness == Brightness.dark;
  Color get warnaMasuk => gelap ? const Color(0xFF7DDB9B) : const Color(0xFF13803B);
  Color get warnaKeluar => gelap ? const Color(0xFFFF9B8F) : const Color(0xFFB42318);
}

ThemeData buatTema(Brightness kecerahan) {
  final gelap = kecerahan == Brightness.dark;
  final latar = gelap ? const Color(0xFF121212) : const Color(0xFFF5F3EC);
  final kartu = gelap ? const Color(0xFF1E1E1E) : Colors.white;
  final tinta = gelap ? const Color(0xFFF2F0EA) : warnaHitam;
  final garis = gelap ? const Color(0xFFE8E6DF) : warnaHitam;

  final skema = ColorScheme.fromSeed(seedColor: warnaLime, brightness: kecerahan).copyWith(
    primary: gelap ? warnaLime : warnaHitam,
    onPrimary: gelap ? warnaHitam : Colors.white,
    secondary: warnaOranye,
    onSecondary: warnaHitam,
    surface: latar,
    onSurface: tinta,
    surfaceContainerLow: kartu,
    surfaceContainer: gelap ? const Color(0xFF262626) : const Color(0xFFECE9E0),
    outline: garis,
  );
  final dasar = ThemeData(colorScheme: skema, useMaterial3: true, fontFamily: fontTeks, scaffoldBackgroundColor: latar);
  final bentukTombol = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radiusInput),
    side: const BorderSide(color: warnaHitam, width: 2),
  );
  const ukuranTombol = Size(64, 52);
  const hurufTombol = TextStyle(fontFamily: fontTeks, fontWeight: FontWeight.w700, fontSize: 15);
  TextStyle? judul(TextStyle? s, double ukuran) =>
      s?.copyWith(fontFamily: fontJudul, fontWeight: FontWeight.w700, fontSize: ukuran, height: 1.05, letterSpacing: -0.5);

  return dasar.copyWith(
    extensions: [
      GayaKasin(
        garis: garis,
        kartu: kartu,
        belum: gelap ? const Color(0xFF2A211B) : const Color(0xFFFFF4EC),
        redup: gelap ? const Color(0xFFB0AEA8) : const Color(0xFF555555),
      ),
    ],
    textTheme: dasar.textTheme.copyWith(
      displaySmall: judul(dasar.textTheme.displaySmall, 40),
      headlineLarge: judul(dasar.textTheme.headlineLarge, 32),
      headlineMedium: judul(dasar.textTheme.headlineMedium, 28),
      headlineSmall: judul(dasar.textTheme.headlineSmall, 24),
      titleLarge: judul(dasar.textTheme.titleLarge, 20),
      titleMedium: dasar.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: latar,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontFamily: fontJudul, fontSize: 24, fontWeight: FontWeight.w700, color: tinta),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kartu,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusInput),
        borderSide: BorderSide(color: garis, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusInput),
        borderSide: BorderSide(color: garis, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusInput),
        borderSide: const BorderSide(color: warnaOranye, width: 2.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: ukuranTombol,
        shape: bentukTombol,
        textStyle: hurufTombol,
        // Di mode gelap tombol utama lime supaya tidak tenggelam di latar hitam.
        backgroundColor: gelap ? warnaLime : warnaHitam,
        foregroundColor: gelap ? warnaHitam : Colors.white,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: ukuranTombol,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusInput)),
        side: BorderSide(color: garis, width: 2),
        foregroundColor: tinta,
        textStyle: hurufTombol,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(0, 48),
        side: BorderSide(color: garis, width: 2),
        selectedBackgroundColor: gelap ? warnaLime : warnaHitam,
        selectedForegroundColor: gelap ? warnaHitam : Colors.white,
        textStyle: hurufTombol.copyWith(fontSize: 14),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: warnaOranye,
      foregroundColor: warnaHitam,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        side: BorderSide(color: warnaHitam, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 70,
      elevation: 0,
      backgroundColor: warnaHitam,
      surfaceTintColor: Colors.transparent,
      indicatorColor: warnaLime,
      indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(color: s.contains(WidgetState.selected) ? warnaHitam : Colors.white),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: fontTeks,
          fontSize: 12,
          color: Colors.white,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: latar,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: latar,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: garis, width: 2)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: warnaHitam,
      contentTextStyle: const TextStyle(fontFamily: fontTeks, color: Colors.white, fontWeight: FontWeight.w600),
      actionTextColor: warnaLime,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusInput),
        side: const BorderSide(color: warnaLime, width: 2),
      ),
    ),
    dividerTheme: DividerThemeData(color: garis.withValues(alpha: 0.2), space: 1),
  );
}
