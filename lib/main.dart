// Titik awal aplikasi. Flutter menjalankan fungsi main() pertama kali.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Siapkan nama hari & bulan dalam bahasa Indonesia.
  await initializeDateFormatting('id_ID');
  // ProviderScope wajib ada supaya Riverpod bisa bekerja.
  runApp(const ProviderScope(child: KasinApp()));
}
