// Bagikan teks/berkas. Di HP pakai lembar Bagikan bawaan. Di browser (laptop),
// lembar Bagikan sering gagal (misalnya di Windows), jadi berkas langsung
// diunduh dan teksnya disalin.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

export 'package:share_plus/share_plus.dart' show XFile;

Future<void> bagikan(
  BuildContext context, {
  String? teks,
  List<XFile> berkas = const [],
  List<String>? namaBerkas,
}) async {
  if (!kIsWeb) {
    await SharePlus.instance.share(
      ShareParams(
        text: teks,
        files: berkas.isEmpty ? null : berkas,
        fileNameOverrides: berkas.isEmpty ? null : namaBerkas,
      ),
    );
    return;
  }
  final pesan = ScaffoldMessenger.maybeOf(context);
  for (final (i, f) in berkas.indexed) {
    await f.saveTo(namaBerkas != null && i < namaBerkas.length ? namaBerkas[i] : f.name);
  }
  if (teks != null && teks.isNotEmpty) await Clipboard.setData(ClipboardData(text: teks));
  final info = berkas.isEmpty
      ? 'Teks disalin, tinggal tempel di WA.'
      : teks == null || teks.isEmpty
      ? 'File sudah diunduh, cek folder Unduhan.'
      : 'Sudah diunduh (cek folder Unduhan) dan teksnya disalin. Tinggal kirim di WA.';
  pesan
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(info)));
}
