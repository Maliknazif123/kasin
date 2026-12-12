// Kerangka aplikasi: tema, bahasa, dan menu bawah.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/anggota/ui/anggota_page.dart';
import 'features/beranda/ui/beranda_page.dart';
import 'features/pengaturan/data/pengaturan_repository.dart';
import 'features/pengaturan/ui/pengaturan_page.dart';
import 'features/perkenalan/ui/mulai_page.dart';
import 'features/rekap/ui/rekap_page.dart';
import 'features/transaksi/ui/form_transaksi_sheet.dart';

class KasinApp extends ConsumerWidget {
  const KasinApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(modeTemaProvider).value ?? ThemeMode.system;
    return MaterialApp(
      title: 'KASIN',
      debugShowCheckedModeBanner: false,
      theme: buatTema(Brightness.light),
      darkTheme: buatTema(Brightness.dark),
      themeMode: mode,
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5, child: child!),
      home: switch (ref.watch(grupProvider)) {
        AsyncData(value: != null) => const Kerangka(),
        AsyncData() => const MulaiPage(),
        AsyncError() => const MulaiPage(),
        _ => const Scaffold(), // masih memuat (sekejap)
      },
    );
  }
}

/// Layar utama dengan menu bawah (Beranda, Anggota, Rekap, Lainnya).
class Kerangka extends StatefulWidget {
  const Kerangka({super.key});

  @override
  State<Kerangka> createState() => _KerangkaState();
}

class _KerangkaState extends State<Kerangka> {
  int _halaman = 0;

  void _ke(int i) => setState(() => _halaman = i);

  @override
  Widget build(BuildContext context) {
    final halaman = [
      BerandaPage(keAnggota: () => _ke(1), keRekap: () => _ke(2)),
      const AnggotaPage(),
      const RekapPage(),
      const PengaturanPage(),
    ];
    return Scaffold(
      body: IndexedStack(index: _halaman, children: halaman),
      floatingActionButton: _halaman == 0
          ? FloatingActionButton(
              tooltip: 'Catat transaksi',
              onPressed: () => bukaFormTransaksi(context),
              child: const Icon(Icons.add, size: 28),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _halaman,
        onDestinationSelected: _ke,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.group_outlined), selectedIcon: Icon(Icons.group), label: 'Anggota'),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Rekap',
          ),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'Lainnya'),
        ],
      ),
    );
  }
}
