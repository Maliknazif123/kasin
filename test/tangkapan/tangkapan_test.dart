// Membuat gambar tangkapan layar untuk pratinjau desain:
//   flutter test --run-skipped test/tangkapan --update-goldens
@Tags(['tangkapan'])
library;

import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kasin/app.dart';
import 'package:kasin/core/database/app_database.dart';
import 'package:kasin/core/providers.dart';
import 'package:kasin/features/perkenalan/ui/mulai_page.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _muatFont() async {
  for (final (keluarga, berat) in [
    ('Inter', ['Regular', 'Medium', 'SemiBold', 'Bold']),
    ('SpaceGrotesk', ['Medium', 'Bold']),
  ]) {
    final loader = FontLoader(keluarga);
    for (final w in berat) {
      loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$keluarga-$w.ttf').readAsBytesSync())));
    }
    await loader.load();
  }
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/home/user/flutter';
  final ikon = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.sublistView(File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf').readAsBytesSync()),
      ),
    );
  await ikon.load();
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  final kini = DateTime(2026, 12, 12, 13, 30);

  Future<void> potret(
    WidgetTester tester,
    String berkas, {
    bool gelap = false,
    bool kosong = false,
    Future<void> Function(WidgetTester)? aksi,
  }) async {
    await tester.runAsync(_muatFont);
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final db = AppDatabase.untukTes(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
    addTearDown(db.close);
    await tester.runAsync(() async {
      if (!kosong) await isiDataContoh(db, kini);
      if (gelap) await db.into(db.pengaturan).insert(PengaturanCompanion.insert(kunci: 'tema', nilai: 'dark'));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db), jamProvider.overrideWithValue(() => kini)],
          child: const KasinApp(),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    if (aksi != null) {
      await aksi(tester);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pumpAndSettle();
    }
    await expectLater(find.byType(KasinApp), matchesGoldenFile('gambar/$berkas.png'));
  }

  Future<void> Function(WidgetTester) keMenu(String label) => (t) async {
    await t.tap(find.text(label).last);
    await t.pumpAndSettle();
  };

  for (final gelap in [false, true]) {
    final akhiran = gelap ? 'gelap' : 'terang';
    testWidgets('mulai $akhiran', (t) => potret(t, '1-mulai-$akhiran', gelap: gelap, kosong: true));
    testWidgets('beranda $akhiran', (t) => potret(t, '2-beranda-$akhiran', gelap: gelap));
    testWidgets('anggota $akhiran', (t) => potret(t, '3-anggota-$akhiran', gelap: gelap, aksi: keMenu('Anggota')));
    testWidgets('rekap $akhiran', (t) => potret(t, '4-rekap-$akhiran', gelap: gelap, aksi: keMenu('Rekap')));
    testWidgets('lainnya $akhiran', (t) => potret(t, '5-lainnya-$akhiran', gelap: gelap, aksi: keMenu('Lainnya')));
    testWidgets(
      'arisan $akhiran',
      (t) => potret(
        t,
        '7-arisan-$akhiran',
        gelap: gelap,
        aksi: (t) async {
          await keMenu('Lainnya')(t);
          await t.tap(find.text('Arisan'));
          await t.pumpAndSettle();
        },
      ),
    );
    testWidgets(
      'catat $akhiran',
      (t) => potret(
        t,
        '6-catat-$akhiran',
        gelap: gelap,
        aksi: (t) async {
          await t.tap(find.byTooltip('Catat transaksi'));
          await t.pumpAndSettle();
        },
      ),
    );
  }
}
