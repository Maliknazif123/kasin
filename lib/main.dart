// Titik awal aplikasi. Flutter menjalankan fungsi main() pertama kali.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Siapkan nama hari & bulan dalam bahasa Indonesia.
  await initializeDateFormatting('id_ID');
  // HP: tegak saja (tampilan dirancang untuk layar tegak). Tablet boleh diputar.
  final layar = WidgetsBinding.instance.platformDispatcher.views.first;
  if (layar.physicalSize.shortestSide / layar.devicePixelRatio < 600) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }
  // ProviderScope wajib ada supaya Riverpod bisa bekerja.
  runApp(const ProviderScope(child: KasinApp()));
}
