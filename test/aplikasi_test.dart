// Tes alur utama: buka aplikasi dengan data contoh, tandai lunas, ganti tema.

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kasin/app.dart';
import 'package:kasin/core/database/app_database.dart';
import 'package:kasin/core/providers.dart';
import 'package:kasin/features/perkenalan/ui/cara_pakai_page.dart';
import 'package:kasin/features/perkenalan/ui/mulai_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  final kini = DateTime(2026, 12, 12, 13, 30);

  Future<AppDatabase> buka(WidgetTester tester, {bool contoh = true, bool tutorial = false}) async {
    final db = AppDatabase.untukTes(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    // Database berjalan di luar jam palsu tes, jadi ditunggu dengan runAsync.
    await tester.runAsync(() async {
      if (contoh) await isiDataContoh(db, kini);
      if (!tutorial) await db.into(db.pengaturan).insert(PengaturanCompanion.insert(kunci: kunciTutorial, nilai: '1'));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db), jamProvider.overrideWithValue(() => kini)],
          child: const KasinApp(),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    return db;
  }

  /// Ketuk sesuatu yang menulis ke database, lalu tunggu hasilnya tampil.
  Future<void> ketukLaluTunggu(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
  }

  testWidgets('pengguna baru melihat layar mulai', (tester) async {
    await buka(tester, contoh: false);
    expect(find.text('Kas grup tanpa drama.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Coba dulu pakai data contoh'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Aku anggota, mau gabung grup'), findsOneWidget);
    expect(find.text('Coba dulu pakai data contoh'), findsOneWidget);
  });

  testWidgets('pengguna baru melihat tutorial sekali, lalu layar mulai', (tester) async {
    final db = await buka(tester, contoh: false, tutorial: true);
    expect(find.text('Cara pakai KASIN'), findsOneWidget);
    expect(find.text('Kas grup tanpa drama'), findsOneWidget);
    for (var i = 1; i < langkahTutorial.length; i++) {
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Transparan & seru'), findsOneWidget);
    await ketukLaluTunggu(tester, find.text('Mulai pakai KASIN'));
    expect(find.text('Kas grup tanpa drama.'), findsOneWidget);
    final tersimpan = await tester.runAsync(
      () => (db.select(db.pengaturan)..where((p) => p.kunci.equals(kunciTutorial))).getSingleOrNull(),
    );
    expect(tersimpan?.nilai, '1');
  });

  testWidgets('anggota membuka layar gabung grup dari layar mulai', (tester) async {
    await buka(tester, contoh: false);
    await tester.scrollUntilVisible(find.text('Coba dulu pakai data contoh'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Aku anggota, mau gabung grup'));
    await tester.pumpAndSettle();
    expect(find.text('Gabung grup'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'halo!');
    await tester.tap(find.text('Cari grup'));
    await tester.pumpAndSettle();
    expect(find.textContaining('12 huruf/angka'), findsOneWidget);
  });

  testWidgets('beranda menampilkan saldo, yang belum bayar, dan streak', (tester) async {
    await buka(tester);
    // Saldo awal 1.800.000 + 21 iuran x 20.000 - 125.000
    expect(find.text('Rp2.095.000'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Streak 3 minggu'), findsOneWidget);
    expect(find.text('KAS AMAN'), findsOneWidget);
  });

  testWidgets('ketuk anggota menandai lunas', (tester) async {
    await buka(tester);
    await tester.tap(find.text('Anggota').last);
    await tester.pumpAndSettle();
    expect(find.text('3/6'), findsOneWidget);
    await ketukLaluTunggu(tester, find.text('Salsa'));
    expect(find.text('4/6'), findsOneWidget);
    expect(find.textContaining('Salsa lunas'), findsOneWidget);
  });

  testWidgets('simpan nomor WA anggota lewat mode atur', (tester) async {
    final db = await buka(tester);
    await tester.tap(find.text('Anggota').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Atur anggota'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ubah nama Salsa'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nomor WhatsApp (opsional)'), '0812-3456-7890');
    await ketukLaluTunggu(tester, find.text('Simpan'));
    final salsa = await tester.runAsync(
      () => (db.select(db.anggota)..where((a) => a.nama.equals('Salsa'))).getSingle(),
    );
    expect(salsa!.nomorWa, '6281234567890');
  });

  testWidgets('tombol tema mengganti ke mode gelap', (tester) async {
    await buka(tester);
    expect(Theme.of(tester.element(find.text('Kas XII IPA 2'))).brightness, Brightness.light);
    await ketukLaluTunggu(tester, find.byTooltip('Ganti ke mode gelap'));
    expect(Theme.of(tester.element(find.text('Kas XII IPA 2'))).brightness, Brightness.dark);
  });

  testWidgets('kocok arisan lalu simpan pemenang', (tester) async {
    await buka(tester);
    await tester.tap(find.text('Lainnya').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arisan'));
    await tester.pumpAndSettle();
    expect(find.text('2/6 DAPAT'), findsOneWidget);
    await ketukLaluTunggu(tester, find.text('Kocok pemenang'));
    expect(find.text('Siapa yang beruntung?'), findsOneWidget);
    await tester.tap(find.text('Putar sekarang!'));
    for (var i = 0; i < 60 && find.text('Selamat!').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    expect(find.text('Selamat!'), findsOneWidget);
    await ketukLaluTunggu(tester, find.text('Simpan'));
    expect(find.text('3/6 DAPAT'), findsOneWidget);
  });
}
